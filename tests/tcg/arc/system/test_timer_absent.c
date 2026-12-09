/*
 * The registers of a timer or the RTC that is not configured raise an illegal
 * instruction exception, and TIMER_BUILD does not have them. Timer 0 stays.
 *
 * The Makefile removes timer 1 and the RTC: has-timer1=false,has-rtc=false in
 * QEMU, nsim_isa_enable_timer_1=0 nsim_isa_rtc_option=0 in nSIM.
 */

#include "timer_lib.h"

/* An access raises exactly one more exception, which the handler skips */
#define CHECK_ILLEGAL(access)                          \
    do {                                               \
        unsigned before = illegal_instructions;        \
        access;                                        \
        CHECK(illegal_instructions == before + 1);     \
    } while (0)

int main(void)
{
    uint32_t build = aux_read(AUX_TIMER_BUILD);

    timer_irq_init();

    CHECK(build & TIMER_BUILD_TIMER0);
    CHECK(!(build & TIMER_BUILD_TIMER1));
    CHECK(!(build & TIMER_BUILD_RTC));

    CHECK(timer_read(0, TIMER_LIMIT) == TIMER_LIMIT_RESET);
    CHECK(illegal_instructions == 0);

    for (unsigned reg = TIMER_COUNT; reg <= TIMER_LIMIT; reg++) {
        CHECK_ILLEGAL((void)timer_read(1, reg));
        CHECK_ILLEGAL(timer_write(1, reg, 0));
    }

    CHECK_ILLEGAL((void)aux_read(AUX_RTC_CTRL));
    CHECK_ILLEGAL(aux_write(AUX_RTC_CTRL, RTC_CTRL_E));
    CHECK_ILLEGAL((void)aux_read(AUX_RTC_LOW));
#ifndef __ARC64_ARCH64__
    CHECK_ILLEGAL((void)aux_read(AUX_RTC_HIGH));
#endif

    return 0;
}
