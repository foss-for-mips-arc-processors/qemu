/*
 * Timer 0 and timer 1 are present and have their reset values
 */

#include "timer_lib.h"

int main(void)
{
    uint32_t build = aux_read(AUX_TIMER_BUILD);

    CHECK(build & TIMER_BUILD_TIMER0);
    CHECK(build & TIMER_BUILD_TIMER1);

    for (unsigned n = 0; n < NR_TIMERS; n++) {
        CHECK(timer_read(n, TIMER_CONTROL) == 0);
        CHECK(timer_read(n, TIMER_LIMIT) == TIMER_LIMIT_RESET);
    }

    return 0;
}
