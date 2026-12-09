/*
 * A library for the tests of the timers (TIMER0 and TIMER1) and the RTC.
 *
 * The tests test_timer_* and test_rtc_* run on arc, arc32 and arc64 (except
 * the ones that depend on the RTC layout, see the Makefile). Each test checks
 * one thing with CHECK(): the first failed check prints its line and exits
 * with 1, and returning 0 from main() passes.
 *
 * Time is not exact: QEMU counts virtual time and nSIM counts about one cycle
 * per instruction. So the tests use ranges and generous bounds, never exact
 * counts.
 *
 * Interrupts and exceptions of a test need timer_irq_init():
 *   - the timer interrupts (IRQ 16 and 17) count themselves in timer_irqs[]
 *     and acknowledge the timer by writing 0 to CONTROLn;
 *   - an illegal instruction exception is counted in illegal_instructions and
 *     skipped: it can only come from a 32-bit LR/SR;
 *   - a privilege violation exits with 0 after timer_expect_privv().
 */

#include <stddef.h>

#include "timer_lib.h"

/* From crt0.c */
extern void (* const __vector_table[16])(void);
void _exit(int code) __attribute__((noreturn));
void __sys_outc(char c);

#define VECTOR_INSN_ERROR 2
#define VECTOR_PRIVV      7

/*
 * The vector table of the tests: the exceptions of crt0.c, then the timer
 * interrupts. An entry is the size of a pointer. INT_VECTOR_BASE ignores
 * the low 10 bits (11 on ARCv3 64-bit).
 */
static void (*vector_table[32])(void) __attribute__((aligned(2048)));

static uint8_t user_stack[1024] __attribute__((aligned(8)));

static bool privv_expected;

volatile uint32_t timer_irqs[NR_TIMERS];
volatile uint32_t illegal_instructions;

void timer_fail(unsigned line)
{
    const char *text = "FAIL: line ";

    for (; *text; text++) {
        __sys_outc(*text);
    }
    for (unsigned divisor = 10000; divisor; divisor /= 10) {
        __sys_outc('0' + (line / divisor) % 10);
    }
    __sys_outc('\n');

    _exit(1);
}

static void __attribute__((interrupt("ilink"))) timer0_isr(void)
{
    timer_irqs[0]++;
    timer_write(0, TIMER_CONTROL, 0);
}

static void __attribute__((interrupt("ilink"))) timer1_isr(void)
{
    timer_irqs[1]++;
    timer_write(1, TIMER_CONTROL, 0);
}

/* Skip the failed LR or SR, it is a 32-bit instruction */
static void __attribute__((interrupt("ilink"))) illegal_instruction_isr(void)
{
    illegal_instructions++;
    aux_write_ul(AUX_ERET, aux_read_ul(AUX_ERET) + 4);
}

static void privv_isr(void)
{
    _exit(privv_expected ? 0 : 1);
}

void timer_irq_init(void)
{
    for (size_t i = 0; i < 16; i++) {
        vector_table[i] = __vector_table[i];
    }
    vector_table[VECTOR_INSN_ERROR] = illegal_instruction_isr;
    vector_table[VECTOR_PRIVV] = privv_isr;
    vector_table[TIMER_IRQ(0)] = timer0_isr;
    vector_table[TIMER_IRQ(1)] = timer1_isr;
    aux_write_ul(AUX_INT_VECTOR_BASE, (uintptr_t)vector_table);

    for (unsigned n = 0; n < NR_TIMERS; n++) {
        aux_write(AUX_IRQ_SELECT, TIMER_IRQ(n));
        aux_write(AUX_IRQ_PRIORITY, 1);
        aux_write(AUX_IRQ_ENABLE, 1);
    }
}

bool timer_wait_ip(unsigned n)
{
    for (uint32_t i = 0; i < TIMER_WAIT_BOUND; i++) {
        if (timer_read(n, TIMER_CONTROL) & TIMER_IP) {
            return true;
        }
    }

    return false;
}

bool timer_wait_irq(unsigned n)
{
    irq_enable();
    for (uint32_t i = 0; i < TIMER_WAIT_BOUND && !timer_irqs[n]; i++) {
        __asm__ volatile("nop");
    }
    irq_disable();

    return timer_irqs[n] != 0;
}

void timer_delay(void)
{
    for (volatile uint32_t i = 0; i < 20000; i++) {
    }
}

void timer_expect_privv(void)
{
    privv_expected = true;
}

void timer_run_user(void (*fn)(void))
{
    aux_write_ul(AUX_USER_SP, (uintptr_t)(user_stack + sizeof(user_stack)));
    aux_write_ul(AUX_ERET, (uintptr_t)fn);
    aux_write(AUX_ERSTATUS, aux_read(AUX_STATUS32) | STATUS32_U);
    __asm__ volatile("rtie");
    __builtin_unreachable();
}
