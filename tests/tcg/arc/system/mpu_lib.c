/*
 * A library for the MPU tests.
 *
 * The tests test_mpu_v2_* run with MPU version 2, test_mpu_v3_* with version 3.
 *
 * Each test checks one case: it calls mpu_init(), sets regions, enables the
 * MPU and makes one access.
 *
 *   - An access that must complete: return 0 after it. Any exception exits
 *     with 1.
 *   - An access that must raise EV_ProtV: call mpu_expect_protv() before it
 *     and return 1 after it. The handler exits with 0 if ECR, EFA and MPU_ECR
 *     are the expected ones, and with 1 otherwise.
 *   - User mode: mpu_run_user(fn) runs fn in user mode. fn ends with
 *     mpu_user_end(), which raises EV_PrivilegeV: expect it with
 *     mpu_expect_privv() when the access in fn must complete.
 *
 * Accesses go to MPU_AREA, 16 KB of "j_s [blink]", so a jump to an even
 * address in it returns. The program keeps the default permissions MPU_ALL,
 * or mpu_set_program_region() when the defaults deny.
 */

#include <stdbool.h>

#include "mpu_lib.h"

#define AUX_USER_SP         0x00d
#define AUX_STATUS32        0x00a
#define AUX_INT_VECTOR_BASE 0x025
#define AUX_ERET            0x400
#define AUX_ERSTATUS        0x402
#define AUX_ECR             0x403
#define AUX_EFA             0x404

#define STATUS32_U (1u << 7)

#define VECTOR_PROTV 6
#define VECTOR_PRIVV 7

/* From crt0.c */
extern void (* const __vector_table[16])(void);
void _exit(int code) __attribute__((noreturn));

/* MPU_AREA: "j_s [blink]" everywhere */
__asm__(
    "    .section .text.mpu_area, \"ax\"\n"
    "    .balign 0x4000\n"
    "    .global mpu_area\n"
    "mpu_area:\n"
    "    .rept 0x2000\n"
    "    j_s     [blink]\n"
    "    .endr\n"
    "    .text\n"
);

/* The expected exception: its vector, and for EV_ProtV the exact values */
static uint32_t expected_vector;
static uint32_t expected_ecr;
static uint32_t expected_efa;
static uint32_t expected_mpu_ecr;

/* Alone in a 2 KB block, so that a region can cover the table only */
uint32_t mpu_vector_table[MPU_MIN_REGION_SIZE / 4]
    __attribute__((aligned(MPU_MIN_REGION_SIZE)));
static uint8_t user_stack[1024] __attribute__((aligned(8)));

/* EV_ProtV and EV_PrivilegeV: the test passes if it is the expected one */
static void __attribute__((noreturn)) mpu_handler(void)
{
    uint32_t ecr = mpu_aux_read(AUX_ECR);
    bool ok = (ecr >> 16) == expected_vector;

    if (expected_vector == VECTOR_PROTV) {
        ok = ok && ecr == expected_ecr &&
             mpu_aux_read(AUX_EFA) == expected_efa &&
             mpu_aux_read(ARC_AUX_REGNUM_MPU_ECR) == expected_mpu_ecr;
    }

    mpu_aux_write(ARC_AUX_REGNUM_MPU_EN, 0);
    _exit(ok ? 0 : 1);
}

void mpu_init(void)
{
    uint32_t build = mpu_aux_read(ARC_AUX_REGNUM_MPU_BUILD);

    if (FIELD_EX32(build, AUX_MPU_BUILD, REGIONS) == 0) {
        _exit(1);
    }

    for (int i = 0; i < 16; i++) {
        mpu_vector_table[i] = (uint32_t)__vector_table[i];
    }
    mpu_vector_table[VECTOR_PROTV] = (uint32_t)mpu_handler;
    mpu_vector_table[VECTOR_PRIVV] = (uint32_t)mpu_handler;
    mpu_aux_write(AUX_INT_VECTOR_BASE, (uint32_t)mpu_vector_table);

    mpu_aux_write(ARC_AUX_REGNUM_MPU_EN, 0);
    for (uint32_t i = 0; i < FIELD_EX32(build, AUX_MPU_BUILD, REGIONS); i++) {
        mpu_set_region_raw(i, 0, 0);
    }
}

void mpu_set_region_raw(uint32_t region, uint32_t rdb, uint32_t rdp)
{
    mpu_aux_write(ARC_AUX_REGNUM_MPU_RDB0 + 2 * region + 1, rdp);
    mpu_aux_write(ARC_AUX_REGNUM_MPU_RDB0 + 2 * region, rdb);
}

void mpu_set_region(uint32_t region, uint32_t base, uint32_t size, uint32_t perms)
{
    uint32_t code = 0;
    uint32_t rdp;

    /* The size is 2^(SIZE + 1) bytes */
    while ((2u << code) < size) {
        code++;
    }

    rdp = FIELD_DP32(perms, AUX_MPU_RDP, SIZE_LO, code & 3);
    rdp = FIELD_DP32(rdp, AUX_MPU_RDP, SIZE_HI, code >> 2);

    mpu_set_region_raw(region, FIELD_DP32(base, AUX_MPU_RDB, V, 1), rdp);
}

/* kernel.ld places the code and the data at 0x80000000, 8 MB in all */
void mpu_set_program_region(void)
{
    uint32_t build = mpu_aux_read(ARC_AUX_REGNUM_MPU_BUILD);
    uint32_t last = FIELD_EX32(build, AUX_MPU_BUILD, REGIONS) - 1;

    mpu_set_region(last, 0x80000000u, 0x800000u, MPU_ALL);
}

void mpu_enable(uint32_t default_perms)
{
    mpu_aux_write(ARC_AUX_REGNUM_MPU_EN,
                  FIELD_DP32(default_perms, AUX_MPU_EN, EN, 1));
}

void mpu_expect_protv(mpu_access_t access, uint32_t addr, uint32_t region)
{
    /* ECR: EV_ProtV, the cause is the access type, the parameter is MPU */
    expected_vector = VECTOR_PROTV;
    expected_ecr = (VECTOR_PROTV << 16) | (access << 8) | 0x04;
    expected_efa = addr;

    expected_mpu_ecr = FIELD_DP32(0, AUX_MPU_ECR, EC_CODE, VECTOR_PROTV);
    expected_mpu_ecr = FIELD_DP32(expected_mpu_ecr, AUX_MPU_ECR, VT, access);
    expected_mpu_ecr = FIELD_DP32(expected_mpu_ecr, AUX_MPU_ECR, MR, region);
}

void mpu_expect_privv(void)
{
    expected_vector = VECTOR_PRIVV;
}

void mpu_run_user(void (*fn)(void))
{
    mpu_aux_write(AUX_USER_SP, (uint32_t)(user_stack + sizeof(user_stack)));
    mpu_aux_write(AUX_ERET, (uint32_t)fn);
    mpu_aux_write(AUX_ERSTATUS, mpu_aux_read(AUX_STATUS32) | STATUS32_U);
    __asm__ volatile("rtie");
    __builtin_unreachable();
}

void mpu_user_end(void)
{
    /* MPU_EN is a kernel-only register */
    mpu_aux_read(ARC_AUX_REGNUM_MPU_EN);
    __builtin_unreachable();
}
