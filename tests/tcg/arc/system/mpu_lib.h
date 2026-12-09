#ifndef MPU_LIB_H
#define MPU_LIB_H

#include <stdint.h>

/* The FIELD() macros of QEMU's hw/registerfields.h that aux_mpu.h needs */
#define FIELD(reg, field, shift, length)                                  \
    enum { R_ ## reg ## _ ## field ## _SHIFT = (shift) };                 \
    enum { R_ ## reg ## _ ## field ## _LENGTH = (length) };               \
    enum { R_ ## reg ## _ ## field ## _MASK =                             \
           (uint32_t)((~0ULL >> (64 - (length))) << (shift)) };

#define FIELD_EX32(storage, reg, field)                                   \
    (((uint32_t)(storage) & R_ ## reg ## _ ## field ## _MASK) >>          \
     R_ ## reg ## _ ## field ## _SHIFT)

#define FIELD_DP32(storage, reg, field, val)                              \
    (((uint32_t)(storage) & ~(uint32_t)R_ ## reg ## _ ## field ## _MASK) | \
     (((uint32_t)(val) << R_ ## reg ## _ ## field ## _SHIFT) &            \
      R_ ## reg ## _ ## field ## _MASK))

/* The MPU registers and fields of QEMU */
#include "../../../../target/arc/aux_mpu.h"

/* Permissions of MPU_RDPn. MPU_EN keeps the default ones at the same bits. */
#define MPU_UE   R_AUX_MPU_RDP_UE_MASK
#define MPU_UW   R_AUX_MPU_RDP_UW_MASK
#define MPU_UR   R_AUX_MPU_RDP_UR_MASK
#define MPU_KE   R_AUX_MPU_RDP_KE_MASK
#define MPU_KW   R_AUX_MPU_RDP_KW_MASK
#define MPU_KR   R_AUX_MPU_RDP_KR_MASK
#define MPU_NONE 0u
#define MPU_ALL  (MPU_UE | MPU_UW | MPU_UR | MPU_KE | MPU_KW | MPU_KR)

/* The minimum region size of version 2, also a valid size for version 3 */
#define MPU_MIN_REGION_SIZE 2048u

/* MPU_ECR.MR when no region contains the address */
#define MPU_MR_NONE 0xffu

/* The exception vector table of the tests, alone in a 2 KB block */
extern uint32_t mpu_vector_table[MPU_MIN_REGION_SIZE / 4];

extern char mpu_area[];
#define MPU_AREA      ((uint32_t)mpu_area)
#define MPU_AREA_SIZE 0x4000u

/* The ECR cause code and MPU_ECR.VT of a violation */
typedef enum {
    MPU_EXECUTE  = 0,
    MPU_LOAD     = 1,
    MPU_STORE    = 2,
    MPU_EXCHANGE = 3,   /* EX: read-modify-write */
} mpu_access_t;

static inline uint32_t mpu_aux_read(uint32_t reg)
{
    uint32_t value;

    __asm__ volatile("lr %0, [%1]" : "=r"(value) : "r"(reg) : "memory");
    return value;
}

static inline void mpu_aux_write(uint32_t reg, uint32_t value)
{
    __asm__ volatile("sr %0, [%1]" : : "r"(value), "r"(reg) : "memory");
}

/*
 * Prevent converting a word read/store to a series of byte reads/stores,
 * which would not raise a protection violation.
 */
static inline uint32_t mpu_load(uint32_t addr)
{
    uint32_t value;

    __asm__ volatile("ld %0, [%1]" : "=r"(value) : "r"(addr) : "memory");
    return value;
}

static inline void mpu_store(uint32_t addr)
{
    __asm__ volatile("st %0, [%1]" : : "r"(0), "r"(addr) : "memory");
}

static inline void mpu_exchange(uint32_t addr)
{
    uint32_t value = 0;

    __asm__ volatile("ex %0, [%1]" : "+r"(value) : "r"(addr) : "memory");
}

static inline void mpu_execute(uint32_t addr)
{
    ((void (*)(void))addr)();
}

/* Install the exception handler, disable the MPU and clear all regions */
void mpu_init(void);

/* size is a power of two: 2 KB at least for version 2, 32 bytes for version 3 */
void mpu_set_region(uint32_t region, uint32_t base, uint32_t size, uint32_t perms);
void mpu_set_region_raw(uint32_t region, uint32_t rdb, uint32_t rdp);

/* The lowest-priority region, all permissions for the whole program */
void mpu_set_program_region(void);

void mpu_enable(uint32_t default_perms);

/* The test passes when this violation is raised: "region" or MPU_MR_NONE */
void mpu_expect_protv(mpu_access_t access, uint32_t addr, uint32_t region);

/* The test passes when EV_PrivilegeV is raised, see mpu_user_end() */
void mpu_expect_privv(void);

/* Run fn in user mode, it does not return */
void mpu_run_user(void (*fn)(void)) __attribute__((noreturn));

/* The end of fn in user mode: raise EV_PrivilegeV */
void mpu_user_end(void) __attribute__((noreturn));

#endif
