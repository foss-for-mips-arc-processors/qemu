/*
 * RTC_CTRL.A0 and RTC_CTRL.A1 tell that RTC_LOW and then RTC_HIGH were read
 * without an interrupt, an exception or a write of RTC_CTRL in between. Each
 * read of RTC_CTRL clears them.
 */

#include "timer_lib.h"

/* The state of A0 and A1 as 0 to 3 after a sequence of reads */
#define A0A1(ctrl) ((ctrl) >> 30)

static void rtc_restart(void)
{
    aux_write(AUX_RTC_CTRL, RTC_CTRL_E);
}

/* A timer interrupt, handled with the CPU interrupts enabled for a moment */
static void raise_irq(void)
{
    timer_write(0, TIMER_LIMIT, TIMER_LIMIT_LONG);
    timer_write(0, TIMER_COUNT, 0);
    timer_write(0, TIMER_CONTROL, TIMER_IE);
    CHECK(timer_wait_irq(0));
    timer_irqs[0] = 0;
}

int main(void)
{
    timer_irq_init();

    rtc_restart();
    (void)aux_read(AUX_RTC_LOW);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 1);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 0);

    rtc_restart();
    (void)aux_read(AUX_RTC_LOW);
    (void)aux_read(AUX_RTC_HIGH);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 3);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 0);

    /* RTC_HIGH alone does nothing, and then RTC_LOW sets A0 only */
    rtc_restart();
    (void)aux_read(AUX_RTC_HIGH);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 0);
    (void)aux_read(AUX_RTC_HIGH);
    (void)aux_read(AUX_RTC_LOW);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 1);

    /* Another RTC_LOW clears A1 */
    rtc_restart();
    (void)aux_read(AUX_RTC_LOW);
    (void)aux_read(AUX_RTC_HIGH);
    (void)aux_read(AUX_RTC_LOW);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 1);

    /* A write of RTC_CTRL clears A0 and A1 */
    rtc_restart();
    (void)aux_read(AUX_RTC_LOW);
    (void)aux_read(AUX_RTC_HIGH);
    rtc_restart();
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 0);

    /* An interrupt between RTC_LOW and RTC_HIGH, or after them */
    rtc_restart();
    (void)aux_read(AUX_RTC_LOW);
    raise_irq();
    (void)aux_read(AUX_RTC_HIGH);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 0);

    rtc_restart();
    (void)aux_read(AUX_RTC_LOW);
    (void)aux_read(AUX_RTC_HIGH);
    raise_irq();
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 0);

    /* An interrupt before RTC_LOW is not seen */
    rtc_restart();
    raise_irq();
    (void)aux_read(AUX_RTC_LOW);
    (void)aux_read(AUX_RTC_HIGH);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 3);

    /* An exception between RTC_LOW and RTC_HIGH, or after them */
    rtc_restart();
    (void)aux_read(AUX_RTC_LOW);
    (void)aux_read(AUX_ILLEGAL);
    (void)aux_read(AUX_RTC_HIGH);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 0);

    rtc_restart();
    (void)aux_read(AUX_RTC_LOW);
    (void)aux_read(AUX_RTC_HIGH);
    (void)aux_read(AUX_ILLEGAL);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 0);
    CHECK(illegal_instructions == 2);

    /* They work while the RTC is disabled */
    aux_write(AUX_RTC_CTRL, 0);
    (void)aux_read(AUX_RTC_LOW);
    (void)aux_read(AUX_RTC_HIGH);
    CHECK(A0A1(aux_read(AUX_RTC_CTRL)) == 3);

    return 0;
}
