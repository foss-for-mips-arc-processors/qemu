/*
 * COUNTn counts, a write to COUNTn sets it and it restarts from 0 at LIMITn
 */

#include "timer_lib.h"

int main(void)
{
    for (unsigned n = 0; n < NR_TIMERS; n++) {
        uint32_t c1, c2;

        /* It counts without an interrupt, with a limit that is not reached */
        timer_write(n, TIMER_CONTROL, 0);
        timer_write(n, TIMER_LIMIT, 0x7fffffff);
        timer_write(n, TIMER_COUNT, 0);
        c1 = timer_read(n, TIMER_COUNT);
        timer_delay();
        c2 = timer_read(n, TIMER_COUNT);
        CHECK(c2 > c1);

        /* A write sets the count, which only goes forward from it */
        timer_write(n, TIMER_COUNT, 0x100000);
        c1 = timer_read(n, TIMER_COUNT);
        CHECK(c1 >= 0x100000 && c1 < 0x200000);

        /*
         * At the limit it restarts. QEMU counts host time, so a loaded host
         * may delay the read: half of the limit (about 50 ms) is the margin.
         */
        timer_write(n, TIMER_LIMIT, 100 * TIMER_LIMIT_LONG);
        timer_write(n, TIMER_COUNT, 0);
        timer_write(n, TIMER_CONTROL, TIMER_IE);
        CHECK(timer_wait_ip(n));
        CHECK(timer_read(n, TIMER_COUNT) < 50 * TIMER_LIMIT_LONG);

        timer_write(n, TIMER_CONTROL, 0);
    }

    return 0;
}
