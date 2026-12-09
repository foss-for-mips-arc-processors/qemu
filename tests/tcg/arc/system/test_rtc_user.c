/*
 * RTC_CTRL and RTC_LOW are readable in user mode, a write of RTC_CTRL raises
 * a privilege violation
 */

#include "timer_lib.h"

void _exit(int code) __attribute__((noreturn));

static void user(void)
{
    if (!(aux_read(AUX_RTC_CTRL) & RTC_CTRL_E)) {
        _exit(1);
    }
    (void)aux_read_ul(AUX_RTC_LOW);
    if (illegal_instructions) {
        _exit(1);
    }

    aux_write(AUX_RTC_CTRL, 0);
    _exit(1);
}

int main(void)
{
    CHECK(aux_read(AUX_TIMER_BUILD) & TIMER_BUILD_RTC);

    timer_irq_init();
    aux_write(AUX_RTC_CTRL, RTC_CTRL_E);

    timer_expect_privv();
    timer_run_user(user);
}
