/*
 * ARCv3 64-bit: RTC_LOW is the whole 64-bit count, there is no RTC_HIGH and
 * RTC_CTRL.A0 and RTC_CTRL.A1 are always 0
 */

#include "timer_lib.h"

int main(void)
{
    uint64_t c1, c2;

    timer_irq_init();

    aux_write(AUX_RTC_CTRL, RTC_CTRL_E);
    c1 = aux_read_ul(AUX_RTC_LOW);
    timer_delay();
    c2 = aux_read_ul(AUX_RTC_LOW);
    CHECK(c2 > c1);
    CHECK(aux_read(AUX_RTC_CTRL) == RTC_CTRL_E);

    CHECK(illegal_instructions == 0);
    (void)aux_read(AUX_RTC_HIGH);
    CHECK(illegal_instructions == 1);

    return 0;
}
