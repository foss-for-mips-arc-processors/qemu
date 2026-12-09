/*
 * The interrupt of a timer is raised at LIMITn with CONTROLn.IE and it is
 * IRQ 16 for timer 0 and IRQ 17 for timer 1. The handler writes CONTROLn,
 * which lowers the interrupt: it is raised once.
 */

#include "timer_lib.h"

int main(void)
{
    timer_irq_init();

    for (unsigned n = 0; n < NR_TIMERS; n++) {
        CHECK(timer_irqs[n] == 0);

        timer_write(n, TIMER_LIMIT, TIMER_LIMIT_LONG);
        timer_write(n, TIMER_COUNT, 0);
        timer_write(n, TIMER_CONTROL, TIMER_IE);
        CHECK(timer_wait_irq(n));

        /* The handler has cleared IE and IP, and the other timer is quiet */
        timer_delay();
        CHECK(timer_read(n, TIMER_CONTROL) == 0);
        CHECK(timer_irqs[n] == 1);
        CHECK(timer_irqs[1 - n] == (n == 0 ? 0 : 1));
    }

    return 0;
}
