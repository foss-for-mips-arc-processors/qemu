/*
 * RTC_CTRL.E starts and stops the count, and RTC_CTRL.C clears it
 */

#include "timer_lib.h"

/* nSIM for ARCv3 64-bit ignores RTC_CTRL.C, the PRM says it clears the count */
#if defined(ARC_NSIM) && defined(__ARC64_ARCH64__)
#define RTC_C_CLEARS 0
#else
#define RTC_C_CLEARS 1
#endif

int main(void)
{
    uint64_t c1, c2;

    /* It counts when it is enabled */
    aux_write(AUX_RTC_CTRL, RTC_CTRL_E);
    CHECK(aux_read(AUX_RTC_CTRL) == RTC_CTRL_E);
    c1 = rtc_count();
    timer_delay();
    c2 = rtc_count();
    CHECK(c2 > c1);

    /* It keeps its value when it is disabled */
    aux_write(AUX_RTC_CTRL, 0);
    c1 = rtc_count();
    CHECK(c1 != 0);
    timer_delay();
    CHECK(rtc_count() == c1);

    /* and it counts from there when it is enabled again */
    aux_write(AUX_RTC_CTRL, RTC_CTRL_E);
    timer_delay();
    CHECK(rtc_count() > c1);

    /* C clears the count and always reads as 0 */
    while (rtc_count() < 2 * TIMER_LIMIT_LONG) {
    }
    aux_write(AUX_RTC_CTRL, RTC_CTRL_E | RTC_CTRL_C);
    CHECK(!(aux_read(AUX_RTC_CTRL) & RTC_CTRL_C));
    if (RTC_C_CLEARS) {
        CHECK(rtc_count() < TIMER_LIMIT_LONG);
    }

    return 0;
}
