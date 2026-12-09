/*
 * CONTROLn.IP is set at LIMITn only with CONTROLn.IE, and a write clears it.
 * The CPU interrupts stay disabled.
 */

#include "timer_lib.h"

int main(void)
{
    irq_disable();

    for (unsigned n = 0; n < NR_TIMERS; n++) {
        timer_write(n, TIMER_LIMIT, TIMER_LIMIT_SHORT);

        /* Without IE the limit is reached many times, but IP is not set */
        timer_write(n, TIMER_CONTROL, 0);
        timer_write(n, TIMER_COUNT, 0);
        timer_delay();
        CHECK(!(timer_read(n, TIMER_CONTROL) & TIMER_IP));

        timer_write(n, TIMER_CONTROL, TIMER_IE);
        CHECK(timer_wait_ip(n));
        CHECK(timer_read(n, TIMER_CONTROL) & TIMER_IE);

        /* A write clears IP and IE */
        timer_write(n, TIMER_CONTROL, 0);
        CHECK(timer_read(n, TIMER_CONTROL) == 0);
    }

    return 0;
}
