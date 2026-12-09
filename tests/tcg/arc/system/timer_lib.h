#ifndef TIMER_LIB_H
#define TIMER_LIB_H

#include <stdbool.h>
#include <stdint.h>

#define NR_TIMERS 2

/* AUX registers */
#define AUX_STATUS32        0x00a
#define AUX_USER_SP         0x00d
#define AUX_INT_VECTOR_BASE 0x025
#define AUX_TIMER_BUILD     0x075
#define AUX_RTC_CTRL        0x103
#define AUX_RTC_LOW         0x104
#define AUX_RTC_HIGH        0x105
#define AUX_IRQ_PRIORITY    0x206
#define AUX_ERET            0x400
#define AUX_ERSTATUS        0x402
#define AUX_IRQ_SELECT      0x40b
#define AUX_IRQ_ENABLE      0x40c

/* An AUX register that does not exist: its LR raises an illegal instruction */
#define AUX_ILLEGAL         0x7ff

#define STATUS32_U (1u << 7)

/* The registers of a timer: COUNTn, CONTROLn and LIMITn */
#define TIMER_COUNT   0
#define TIMER_CONTROL 1
#define TIMER_LIMIT   2

#define TIMER_IE (1u << 0)
#define TIMER_IP (1u << 3)

#define TIMER_LIMIT_RESET 0x00ffffffu
#define TIMER_IRQ(n)      (16 + (n))

#define TIMER_BUILD_TIMER0 (1u << 8)
#define TIMER_BUILD_TIMER1 (1u << 9)
#define TIMER_BUILD_RTC    (1u << 10)

#define RTC_CTRL_E  (1u << 0)
#define RTC_CTRL_C  (1u << 1)
#define RTC_CTRL_A0 (1u << 30)
#define RTC_CTRL_A1 (1u << 31)

/* A limit that is reached in about 10 us in QEMU, and one that takes 1 ms */
#define TIMER_LIMIT_SHORT 1000u
#define TIMER_LIMIT_LONG  100000u

/* Cycles that no test waits for */
#define TIMER_WAIT_BOUND 30000000u

extern volatile uint32_t timer_irqs[NR_TIMERS];
extern volatile uint32_t illegal_instructions;

#define CHECK(condition)                      \
    do {                                      \
        if (!(condition)) {                   \
            timer_fail(__LINE__);             \
        }                                     \
    } while (0)

void timer_fail(unsigned line) __attribute__((noreturn));

/* Install the vector table and enable the timer interrupts with priority 1 */
void timer_irq_init(void);

/* Wait (bounded) until CONTROLn.IP is set, with the CPU interrupts disabled */
bool timer_wait_ip(unsigned n);

/* Enable the CPU interrupts and wait (bounded) for the interrupt of timer n */
bool timer_wait_irq(unsigned n);

/* A pause of a few hundreds of microseconds in QEMU */
void timer_delay(void);

/* The test passes when a privilege violation is raised */
void timer_expect_privv(void);

/* Run fn in user mode, it does not return */
void timer_run_user(void (*fn)(void)) __attribute__((noreturn));

/* 32-bit AUX access: LR and SR */
static inline uint32_t aux_read(uint32_t reg)
{
    uint32_t value;

    __asm__ volatile("lr %0, [%1]" : "=r"(value) : "r"(reg) : "memory");
    return value;
}

static inline void aux_write(uint32_t reg, uint32_t value)
{
    __asm__ volatile("sr %0, [%1]" : : "r"(value), "r"(reg) : "memory");
}

/* AUX access of the size of a register: LRL and SRL on ARC64 */
#ifdef __ARC64_ARCH64__
static inline uint64_t aux_read_ul(uint32_t reg)
{
    uint64_t value;

    __asm__ volatile("lrl %0, [%1]" : "=r"(value) : "r"((uint64_t)reg) : "memory");
    return value;
}

static inline void aux_write_ul(uint32_t reg, uint64_t value)
{
    __asm__ volatile("srl %0, [%1]" : : "r"(value), "r"((uint64_t)reg) : "memory");
}
#else
static inline uint32_t aux_read_ul(uint32_t reg)
{
    return aux_read(reg);
}

static inline void aux_write_ul(uint32_t reg, uint32_t value)
{
    aux_write(reg, value);
}
#endif

static inline void irq_disable(void)
{
    __asm__ volatile("clri" : : : "memory");
}

/* IE = 1 and E = 1: the interrupts with priority 0 and 1 are taken */
static inline void irq_enable(void)
{
    __asm__ volatile("seti 0x11" : : : "memory");
}

/* COUNT0 is 0x21 and COUNT1 is 0x100, then CONTROLn and LIMITn follow */
static inline uint32_t timer_aux(unsigned n, unsigned reg)
{
    return (n == 0 ? 0x21 : 0x100) + reg;
}

static inline uint32_t timer_read(unsigned n, unsigned reg)
{
    return aux_read(timer_aux(n, reg));
}

static inline void timer_write(unsigned n, unsigned reg, uint32_t value)
{
    aux_write(timer_aux(n, reg), value);
}

/* The 64-bit count of the RTC, read atomically as the PRM says */
static inline uint64_t rtc_count(void)
{
#ifdef __ARC64_ARCH64__
    return aux_read_ul(AUX_RTC_LOW);
#else
    uint32_t low, high;

    do {
        low = aux_read(AUX_RTC_LOW);
        high = aux_read(AUX_RTC_HIGH);
    } while (!(aux_read(AUX_RTC_CTRL) & RTC_CTRL_A1));

    return ((uint64_t)high << 32) | low;
#endif
}

#endif /* TIMER_LIB_H */
