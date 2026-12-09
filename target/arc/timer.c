#include "qemu/osdep.h"
#include "qemu/main-loop.h"
#include "qemu/timer.h"
#include "qemu/host-utils.h"
#include "qemu/log.h"
#include "hw/irq.h"
#include "cpu.h"
#include "aux.h"
#include "timer.h"

#define arc_timer_enabled(timer) FIELD_EX32(timer, AUX_TIMER_CONTROL, IE)
#define arc_timer_set_pending(timer) FIELD_DP32(timer, AUX_TIMER_CONTROL, IP, 1);

/*
 * An ARC core may be configured with up 2 timers: TIMER0 and TIMER1. Both of
 * them are connected to IRQ 16 and IRQ 17 lines respectively. Timers are
 * connected to a system clock signal which operates even in sleep state.
 *
 * These timers are configured and examined through these AUX registers:
 *
 *     COUNT0,   0x21, RW - the current count value of a timer
 *     CONTROL0, 0x22, RW - controls timer's behavior,
 *     LIMIT0,   0x23, RW - it's the value after which an interrupt
 *                          is generated, 0x00FFFFFF on reset
 *
 * There is the same set of registers for TIMER1:
 *
 *     COUNT1,   0x100, RW
 *     CONTROL1, 0x101, RW
 *     LIMIT1,   0x102, RW
 *
 * When COUNTn reaches LIMITn and CONTROLn.IE == 1, then an interrupt is
 * generated and CONTROLn.IP is set to 1. An interrupt handler must clear
 * CONTROLn.IP bit to reset a timer. Writing to CONTROLn leads to resetting
 * of COUNTn and deasserting of an IRQ line.
 *
 * How to program a timer n:
 *
 *     1. Write 0 to CONTROLn to disable interrupts.
 *     2. Write the limit value to LIMITn.
 *     3. Write 1 to CONTROLn to enable interrupts and reset COUNTn.
 *
 * Implementation details:
 *
 *     1. It's necessary to take a lock through BQL_LOCK_GUARD() because
 *        a QEMU timer callback is called from the different thread
 *        of the main loop with BQL lock.
 *     2. Support of NH, W and TD bits of CONTROLn is not implemented yet.
 *     3. The processor timers are driven by the virtual clock. The
 *        CPU frequency (cfg.freq_hz) is used to convert between counted
 *        clock cycles and nanoseconds.
 *     4. IP=1 only when IE=1 - this is not obvious from PRM
 *
 * TODO: Set IP = 1 immediately when IE == 1 && LIMITn == 0 in arc_timer_rearm()
 */

static uint64_t arc_timer_cycles_to_ns(ARCCPU *cpu, uint64_t cycles)
{
    return muldiv64(cycles, NANOSECONDS_PER_SECOND, cpu->cfg.freq_hz);
}

static uint64_t arc_timer_ns_to_cycles(ARCCPU *cpu, uint64_t ns)
{
    return muldiv64(ns, cpu->cfg.freq_hz, NANOSECONDS_PER_SECOND);
}

static void arc_timer_check_present(CPUARCState *env, unsigned n, uintptr_t retaddr)
{
    g_assert(n < ARC_NR_OF_TIMERS);

    ARCCPU *cpu = env_archcpu(env);

    if ((n == 0 && !cpu->cfg.has_timer0) || (n == 1 && !cpu->cfg.has_timer1)) {
        qemu_log_mask(LOG_GUEST_ERROR, "arc: timer%u: register access without a timer\n", n);
        arc_raise_exception(env, ARC_EXCP_ILLEGAL_INSTRUCTION, 0, retaddr);
    }
}

/* Current count value of a timer, derived from the elapsed virtual time */
static target_ulong arc_timer_count(CPUARCState *env, unsigned n)
{
    g_assert(n < ARC_NR_OF_TIMERS);

    ARCCPU *cpu = env_archcpu(env);
    uint64_t now = qemu_clock_get_ns(QEMU_CLOCK_VIRTUAL);
    uint64_t cycles = arc_timer_ns_to_cycles(cpu, now - env->timer_last_clk[n]);

    /* Return limit value if a timer callback is not called yet */
    if (env->aux_timer_limit[n] && cycles > env->aux_timer_limit[n]) {
        cycles = env->aux_timer_limit[n];
    }

    return cycles;
}

/* (Re)arm the host timer to fire when COUNTn reaches LIMITn */
static void arc_timer_rearm(CPUARCState *env, unsigned n)
{
    g_assert(n < ARC_NR_OF_TIMERS);

    ARCCPU *cpu = env_archcpu(env);
    uint64_t expire;

    /* The host timer is created by cpu_arc_clock_init() after a CPU reset */
    if (!env->cpu_timer[n]) {
        return;
    }

    if (env->aux_timer_limit[n] == 0) {
        timer_del(env->cpu_timer[n]);
        return;
    }

    expire = env->timer_last_clk[n] + arc_timer_cycles_to_ns(cpu, env->aux_timer_limit[n]);
    timer_mod(env->cpu_timer[n], expire);
}

static void arc_timer_expire(CPUARCState *env, unsigned n)
{
    g_assert(n < ARC_NR_OF_TIMERS); 
    g_assert(bql_locked());

    qemu_log_mask(CPU_LOG_INT, "arc: timer%u: limit reached\n", n);

    /* Restart counting from 0 */
    env->timer_last_clk[n] = qemu_clock_get_ns(QEMU_CLOCK_VIRTUAL);

    if (arc_timer_enabled(env->aux_timer_control[n])) {
        /* IP=1 only when IE=1 - this is not obvious from PRM */
        env->aux_timer_control[n] = arc_timer_set_pending(env->aux_timer_control[n]);
        qemu_irq_raise((qemu_irq)env->irq[ARC_TIMER_IRQ(n)]);
    }

    arc_timer_rearm(env, n);
}

static target_ulong arc_timer_count_get(CPUARCState *env, unsigned n, uintptr_t retaddr)
{
    arc_timer_check_present(env, n, retaddr);

    BQL_LOCK_GUARD();

    return arc_timer_count(env, n);
}

static void arc_timer_count_set(CPUARCState *env, unsigned n, target_ulong value, uintptr_t retaddr)
{
    ARCCPU *cpu = env_archcpu(env);
    uint64_t now;

    arc_timer_check_present(env, n, retaddr);

    now = qemu_clock_get_ns(QEMU_CLOCK_VIRTUAL);

    BQL_LOCK_GUARD();

    /* Anchor the count's zero point so that the current count equals value */
    env->timer_last_clk[n] = now - arc_timer_cycles_to_ns(cpu, value);
    arc_timer_rearm(env, n);
}

static uint32_t arc_timer_control_get(CPUARCState *env, unsigned n, uintptr_t retaddr)
{
    arc_timer_check_present(env, n, retaddr);

    BQL_LOCK_GUARD();

    return env->aux_timer_control[n];
}

static void arc_timer_control_set(CPUARCState *env, unsigned n, uint32_t value, uintptr_t retaddr)
{
    arc_timer_check_present(env, n, retaddr);

    BQL_LOCK_GUARD();

    /* Any write to CONTROLn de-asserts the timer interrupt */
    qemu_irq_lower((qemu_irq)env->irq[ARC_TIMER_IRQ(n)]);

    env->aux_timer_control[n] = arc_filter_aux_timer_control(value);

    /* Rearm in case IE changed (check TODO in top comments) */
    arc_timer_rearm(env, n);
}

static target_ulong arc_timer_limit_get(CPUARCState *env, unsigned n, uintptr_t retaddr)
{
    arc_timer_check_present(env, n, retaddr);

    BQL_LOCK_GUARD();

    return env->aux_timer_limit[n];
}

static void arc_timer_limit_set(CPUARCState *env, unsigned n, target_ulong value, uintptr_t retaddr)
{
    arc_timer_check_present(env, n, retaddr);

    BQL_LOCK_GUARD();

    env->aux_timer_limit[n] = value;
    arc_timer_rearm(env, n);
}

static void arc_timer0_cb(void *opaque)
{
    arc_timer_expire(&((ARCCPU *)opaque)->env, 0);
}

static void arc_timer1_cb(void *opaque)
{
    arc_timer_expire(&((ARCCPU *)opaque)->env, 1);
}

target_ulong arc_aux_timer0_count_read(CPUARCState *env, uintptr_t retaddr)
{
    return arc_timer_count_get(env, 0, retaddr);
}

void arc_aux_timer0_count_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_timer_count_set(env, 0, value, retaddr);
}

target_ulong arc_aux_timer0_control_read(CPUARCState *env, uintptr_t retaddr)
{
    return arc_timer_control_get(env, 0, retaddr);
}

void arc_aux_timer0_control_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_timer_control_set(env, 0, value, retaddr);
}

target_ulong arc_aux_timer0_limit_read(CPUARCState *env, uintptr_t retaddr)
{
    return arc_timer_limit_get(env, 0, retaddr);
}

void arc_aux_timer0_limit_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_timer_limit_set(env, 0, value, retaddr);
}

target_ulong arc_aux_timer1_count_read(CPUARCState *env, uintptr_t retaddr)
{
    return arc_timer_count_get(env, 1, retaddr);
}

void arc_aux_timer1_count_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_timer_count_set(env, 1, value, retaddr);
}

target_ulong arc_aux_timer1_control_read(CPUARCState *env, uintptr_t retaddr)
{
    return arc_timer_control_get(env, 1, retaddr);
}

void arc_aux_timer1_control_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_timer_control_set(env, 1, value, retaddr);
}

target_ulong arc_aux_timer1_limit_read(CPUARCState *env, uintptr_t retaddr)
{
    return arc_timer_limit_get(env, 1, retaddr);
}

void arc_aux_timer1_limit_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_timer_limit_set(env, 1, value, retaddr);
}

target_ulong arc_aux_timer_build_read(CPUARCState *env, uintptr_t retaddr)
{
    return env_archcpu(env)->aux_timer_build;
}

void arc_timers_reset(ARCCPU *cpu)
{
    CPUARCState *env = &cpu->env;
    uint64_t now = qemu_clock_get_ns(QEMU_CLOCK_VIRTUAL);

    if (cpu->cfg.has_timer0) {
        env->aux_timer_control[0] = 0;
        env->aux_timer_limit[0] = ARC_TIMER_LIMIT_RESET;
        env->timer_last_clk[0] = now;
        arc_timer_rearm(env, 0);
    }

    if (cpu->cfg.has_timer1) {
        env->aux_timer_control[1] = 0;
        env->aux_timer_limit[1] = ARC_TIMER_LIMIT_RESET;
        env->timer_last_clk[1] = now;
        arc_timer_rearm(env, 1);
    }
} 

void cpu_arc_clock_init(ARCCPU *cpu)
{
    CPUARCState *env = &cpu->env;
    uint64_t now = qemu_clock_get_ns(QEMU_CLOCK_VIRTUAL);

    if (cpu->cfg.has_timer0) {
        env->cpu_timer[0] = timer_new_ns(QEMU_CLOCK_VIRTUAL, arc_timer0_cb, cpu);
        env->timer_last_clk[0] = now;
        arc_timer_rearm(env, 0);
    }

    if (cpu->cfg.has_timer1) {
        env->cpu_timer[1] = timer_new_ns(QEMU_CLOCK_VIRTUAL, arc_timer1_cb, cpu);
        env->timer_last_clk[1] = now;
        arc_timer_rearm(env, 1);
    }
}

/*
 * The real-time counter (RTC) is a free-running 64-bit counter driven by the
 * same clock as the processor timers (cfg.freq_hz). It has no interrupts.
 *
 *     RTC_CTRL, 0x103, rW - E starts and stops counting, C clears the count
 *     RTC_LOW,  0x104, r  - count[31:0]
 *     RTC_HIGH, 0x105, r  - count[63:32]
 *
 * ARCv3 64-bit has no RTC_HIGH: RTC_LOW is the whole 64-bit count, read with
 * LRL, and A0/A1 are always 0.
 *
 * CTRL.A0 and CTRL.A1 tell software whether LOW and then HIGH were read
 * atomically:
 *
 *     1. A LOW read sets A0 and clears A1.
 *     2. A HIGH read sets A1 if A0 is set.
 *     3. A CTRL read returns A0 and A1 and clears them.
 *     4. A CTRL write, an interrupt or an exception clears A0 and A1.
 *     5. If HIGH changes between the LOW and the HIGH reads, the sequence
 *        is not atomic. For that, LOW remembers HIGH and the HIGH read
 *        clears A0 and A1 if it is different.
 *
 * Implementation details:
 *
 *     1. The count is rtc_count plus the cycles elapsed since rtc_start_ns
 *        while the RTC is enabled. No QEMU timer is needed.
 *     2. All fields are cleared by a CPU reset: the RTC is disabled and 0.
 *     3. nSIM for ARCv3 64-bit ignores CTRL.C, QEMU follows the PRM.
 */

static void arc_rtc_check_present(CPUARCState *env, const char *name, uintptr_t retaddr)
{
    if (!env_archcpu(env)->cfg.has_rtc) {
        qemu_log_mask(LOG_GUEST_ERROR, "arc: rtc: %s without an RTC\n", name);
        arc_raise_exception(env, ARC_EXCP_ILLEGAL_INSTRUCTION, 0, retaddr);
    }
}

static uint64_t arc_rtc_count(CPUARCState *env)
{
    uint64_t count = env->rtc_count;

    if (env->rtc_enabled) {
        uint64_t now = qemu_clock_get_ns(QEMU_CLOCK_VIRTUAL);

        count += arc_timer_ns_to_cycles(env_archcpu(env), now - env->rtc_start_ns);
    }

    return count;
}

void arc_rtc_atomic_clear(CPUARCState *env)
{
    env->rtc_a0 = false;
    env->rtc_a1 = false;
}

target_ulong arc_aux_rtc_ctrl_read(CPUARCState *env, uintptr_t retaddr)
{
    uint32_t value = 0;

    arc_rtc_check_present(env, "RTC_CTRL", retaddr);

    value = FIELD_DP32(value, AUX_RTC_CTRL, E, env->rtc_enabled);
    value = FIELD_DP32(value, AUX_RTC_CTRL, A0, env->rtc_a0);
    value = FIELD_DP32(value, AUX_RTC_CTRL, A1, env->rtc_a1);
    arc_rtc_atomic_clear(env);

    return value;
}

void arc_aux_rtc_ctrl_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_rtc_check_present(env, "RTC_CTRL", retaddr);

    /* Keep the current count and count from now on, or from 0 if C is set */
    env->rtc_count = FIELD_EX32(value, AUX_RTC_CTRL, C) ? 0 : arc_rtc_count(env);
    env->rtc_start_ns = qemu_clock_get_ns(QEMU_CLOCK_VIRTUAL);
    env->rtc_enabled = FIELD_EX32(value, AUX_RTC_CTRL, E);
    arc_rtc_atomic_clear(env);
}

target_ulong arc_aux_rtc_low_read(CPUARCState *env, uintptr_t retaddr)
{
    uint64_t count;

    arc_rtc_check_present(env, "RTC_LOW", retaddr);

    count = arc_rtc_count(env);

#ifdef TARGET_ARCV3_64
    return count;
#else
    env->rtc_a0 = true;
    env->rtc_a1 = false;
    env->rtc_high_seen = count >> 32;

    return (uint32_t)count;
#endif
}

#ifndef TARGET_ARCV3_64
target_ulong arc_aux_rtc_high_read(CPUARCState *env, uintptr_t retaddr)
{
    uint32_t high;

    arc_rtc_check_present(env, "RTC_HIGH", retaddr);

    high = arc_rtc_count(env) >> 32;

    if (env->rtc_a0) {
        if (high == env->rtc_high_seen) {
            env->rtc_a1 = true;
        } else {
            arc_rtc_atomic_clear(env);
        }
    }

    return high;
}
#endif
