#include <stddef.h>
#include <stdint.h>

/* Symbols provided by kernel.ld */
extern char __stack[];
extern char __SDATA_BEGIN__[];
extern char __JLI_TABLE__[];
extern char __bss_start[];
extern char __bss_end[];
extern void (* const __vector_table[])(void);

int main(void);
void _start(void);
void _exit(int code) __attribute__((noreturn));
void __sys_outc(char c);
void arc_fault(int reason) __attribute__((noreturn, used));

#define SYS_SEMIHOST_exit   1
#define SYS_SEMIHOST_write  4

#define STDOUT_FILENO       1

static inline uintptr_t
arc_semihost1(uintptr_t op, uintptr_t a0)
{
    register uintptr_t r_op __asm__("r8") = op;
    register uintptr_t r_r0 __asm__("r0") = a0;

    __asm__ volatile("swi" : "+r"(r_r0) : "r"(r_op) : "memory");
    return r_r0;
}

static inline uintptr_t
arc_semihost3(uintptr_t op, uintptr_t a0, uintptr_t a1, uintptr_t a2)
{
    register uintptr_t r_op __asm__("r8") = op;
    register uintptr_t r_r0 __asm__("r0") = a0;
    register uintptr_t r_r1 __asm__("r1") = a1;
    register uintptr_t r_r2 __asm__("r2") = a2;

    __asm__ volatile("swi"
                     : "+r"(r_r0)
                     : "r"(r_op), "r"(r_r1), "r"(r_r2)
                     : "memory");
    return r_r0;
}

void _exit(int code)
{
    arc_semihost1(SYS_SEMIHOST_exit, code);
    for (;;) {
        /* not reached */
    }
}

void __sys_outc(char c)
{
    arc_semihost3(SYS_SEMIHOST_write, STDOUT_FILENO, (uintptr_t)&c, 1);
}

static void arc_puts(const char *s)
{
    const char *end = s;

    while (*end) {
        end++;
    }
    arc_semihost3(SYS_SEMIHOST_write, STDOUT_FILENO,
                  (uintptr_t)s, (uintptr_t)(end - s));
}

/*
 * Startup
 */

/* Runs on the final stack once the CPU is set up. */
static void __attribute__((noreturn, used))
_cstart(void)
{
    /*
     * QEMU starts with zeroed RAM and the ELF loader zero-fills .bss, so
     * clearing it is optional. It is off by default: the extra stores
     * would land in test_data of the multiarch memory test and break the
     * plugin access counts. Build with -DCRT0_CLEAR_BSS to enable it
     * (with -fno-tree-loop-distribute-patterns, so the loop does not
     * become a memset() call).
     */
#ifdef CRT0_CLEAR_BSS
    for (char *p = __bss_start; p < __bss_end; p++) {
        *p = 0;
    }
#endif

    _exit(main());
}

void __attribute__((naked, section(".text.init")))
_start(void)
{
#if defined(__ARCHS__) || defined(__ARCV3__)
    /* Set STATUS32.AD (bit 19) to allow unaligned memory accesses. */
    __asm__ volatile("lr    r2, [status32]\n"
                     "bset  r2, r2, 19\n"
                     "flag  r2");
#endif

#ifdef __ARC_CODE_DENSITY__
    /* Base of the JLI (Jump and Link Indexed) table. */
    __asm__ volatile("sr    %0, [jli_base]" : : "i"(__JLI_TABLE__));
#endif

    __asm__ volatile("mov   sp, %0" : : "i"(__stack));
    __asm__ volatile("mov   gp, %0" : : "i"(__SDATA_BEGIN__));

    /* INT_VECTOR_BASE (aux 0x25), see __vector_table below. */
    __asm__ volatile("sr    %0, [0x25]" : : "i"(__vector_table));

    __asm__ volatile("j     _cstart");
}

/*
 * Exceptions
 */

static const char * const arc_fault_names[] = {
    [1]  = "memory_error",
    [2]  = "instruction_error",
    [3]  = "machine_check",
    [4]  = "tlb_miss_i",
    [5]  = "tlb_miss_d",
    [6]  = "prot_v",
    [7]  = "privilege_v",
    [8]  = "swi",
    [9]  = "trap",
    [10] = "extension",
    [11] = "div_zero",
    [12] = "dc_error",
    [13] = "maligned",
};

#define ARC_NUM_EXCEPTIONS 16

static void arc_put_hex(const char *name, uintptr_t val)
{
    char buf[2 + 2 * sizeof(val) + 1];
    int i;

    buf[0] = '0';
    buf[1] = 'x';
    for (i = 0; i < 2 * sizeof(val); i++) {
        unsigned digit = (val >> (4 * (2 * sizeof(val) - 1 - i))) & 0xf;
        buf[2 + i] = digit < 10 ? '0' + digit : 'a' + digit - 10;
    }
    buf[2 + i] = '\0';

    arc_puts(name);
    arc_puts(buf);
    arc_puts("\n");
}

#define ARC_LR(reg) ({                                   \
    uintptr_t __v;                                       \
    __asm__ volatile("lr %0, [" #reg "]" : "=r"(__v));   \
    __v;                                                 \
})

void arc_fault(int reason)
{
    const char *name = NULL;

    if (reason < sizeof(arc_fault_names) / sizeof(arc_fault_names[0])) {
        name = arc_fault_names[reason];
    }

    arc_puts("ARC fault: ");
    arc_puts(name ? name : "unknown");
    arc_puts("\n");
    arc_put_hex("  ERET:     ", ARC_LR(eret));
    arc_put_hex("  ERSTATUS: ", ARC_LR(erstatus));
    arc_put_hex("  ECR:      ", ARC_LR(ecr));
    arc_put_hex("  EFA:      ", ARC_LR(efa));
    _exit(1);
}

#define ARC_VECTOR(n)                                                   \
    static void __attribute__((naked, used))                            \
    arc_vector_##n(void)                                                \
    {                                                                   \
        __asm__ volatile("mov   r0, " #n "\n"                           \
                         "j     arc_fault");                            \
    }

ARC_VECTOR(1)  ARC_VECTOR(2)  ARC_VECTOR(3)  ARC_VECTOR(4)
ARC_VECTOR(5)  ARC_VECTOR(6)  ARC_VECTOR(7)  ARC_VECTOR(8)
ARC_VECTOR(9)  ARC_VECTOR(10) ARC_VECTOR(11) ARC_VECTOR(12)
ARC_VECTOR(13) ARC_VECTOR(14) ARC_VECTOR(15)

/*
 * Entry 0 is the reset vector. kernel.ld places this section on the
 * alignment INT_VECTOR_BASE requires.
 */
void (* const __vector_table[ARC_NUM_EXCEPTIONS])(void)
    __attribute__((section(".vectors"), used)) = {
    _start,
    arc_vector_1,  arc_vector_2,  arc_vector_3,  arc_vector_4,
    arc_vector_5,  arc_vector_6,  arc_vector_7,  arc_vector_8,
    arc_vector_9,  arc_vector_10, arc_vector_11, arc_vector_12,
    arc_vector_13, arc_vector_14, arc_vector_15,
};
