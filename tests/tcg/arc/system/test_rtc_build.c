/*
 * The RTC is present, disabled after reset and holds 0
 */

#include "timer_lib.h"

int main(void)
{
    CHECK(aux_read(AUX_TIMER_BUILD) & TIMER_BUILD_RTC);
    CHECK(aux_read(AUX_RTC_CTRL) == 0);
    CHECK(rtc_count() == 0);

    timer_delay();
    CHECK(rtc_count() == 0);

    return 0;
}
