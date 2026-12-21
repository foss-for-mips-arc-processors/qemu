/*
 * Library of the tests that expect an Instruction Error exception or a trap and
 * go on after it.
 *
 * exc_init() installs the handlers. The handler of Instruction Error saves ECR,
 * EFA, ERET and ERSTATUS, counts the exceptions, clears STATUS32.DE and
 * returns to exc_resume. The handler of EV_Trap counts the exceptions, saves
 * ERET and returns to it, that is after TRAP_S. They only change r0, so a test
 * may check several cases one after another, see macros_exc.inc.
 */

#include <stdint.h>

extern void (* const __vector_table[16])(void);
void exc_init(void);

#define AUX_INT_VECTOR_BASE      0x25
#define VECTOR_INSTRUCTION_ERROR 2
#define VECTOR_TRAP              9

volatile uint32_t exc_count;
volatile uint32_t exc_ecr;
volatile uint32_t exc_efa;
volatile uint32_t exc_eret;
volatile uint32_t exc_erstatus;
/* Where the handler returns to */
volatile uint32_t exc_resume;

/* INT_VECTOR_BASE needs an aligned table */
static void (*vector_table[16])(void) __attribute__((aligned(2048)));

/* Naked: it must not change any register but r0 */
static void __attribute__((naked, used)) exc_handler(void)
{
    __asm__ volatile(
        "lr     r0, [0x403]\n"          /* ECR */
        "st     r0, [exc_ecr]\n"
        "lr     r0, [0x404]\n"          /* EFA */
        "st     r0, [exc_efa]\n"
        "lr     r0, [0x400]\n"          /* ERET */
        "st     r0, [exc_eret]\n"
        "lr     r0, [0x402]\n"          /* ERSTATUS */
        "st     r0, [exc_erstatus]\n"
        "ld     r0, [exc_count]\n"
        "add    r0, r0, 1\n"
        "st     r0, [exc_count]\n"
        /* Do not jump to BTA after RTIE, ERET is exc_resume */
        "lr     r0, [0x402]\n"
        "bic    r0, r0, 0x40\n"         /* STATUS32.DE */
        "sr     r0, [0x402]\n"
        "ld     r0, [exc_resume]\n"
        "sr     r0, [0x400]\n"
        "rtie\n");
}

/* Naked: it must not change any register but r0 */
static void __attribute__((naked, used)) exc_trap_handler(void)
{
    __asm__ volatile(
        "lr     r0, [0x400]\n"          /* ERET */
        "st     r0, [exc_eret]\n"
        "ld     r0, [exc_count]\n"
        "add    r0, r0, 1\n"
        "st     r0, [exc_count]\n"
        "rtie\n");
}

void exc_init(void)
{
    for (int i = 0; i < 16; i++) {
        vector_table[i] = __vector_table[i];
    }
    vector_table[VECTOR_INSTRUCTION_ERROR] = exc_handler;
    vector_table[VECTOR_TRAP] = exc_trap_handler;
    __asm__ volatile("sr %0, [%1]"
                     : : "r"(vector_table), "r"(AUX_INT_VECTOR_BASE)
                     : "memory");
}
