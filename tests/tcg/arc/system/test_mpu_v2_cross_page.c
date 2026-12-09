/*
 * The same as test_mpu_v2_cross_border, when the border of the regions is also
 * a border of two target pages of QEMU (4 KB)
 *
 * TODO: QEMU splits an access that crosses a page and checks both parts, so it
 * raises EV_ProtV for the second page, although the first byte is allowed. The
 * test runs on nSIM only until it is fixed, see arc_mpu_tlb_fill().
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t base = MPU_AREA + 0x1000;

    mpu_init();
    mpu_set_region(0, base, 0x1000, MPU_NONE);
    mpu_enable(MPU_ALL);

    mpu_load(base - 2);

    return 0;
}
