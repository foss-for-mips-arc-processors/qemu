/*
 * EX in a read-only page that a load has cached in QEMU's TLB: the store of
 * EX still raises a read-modify-write EV_ProtV. The region is a whole target
 * page (4 KB), so QEMU caches its permissions.
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(0, MPU_AREA, 0x1000, MPU_KR);
    mpu_enable(MPU_ALL);

    mpu_load(MPU_AREA);

    mpu_expect_protv(MPU_EXCHANGE, MPU_AREA, 0);
    mpu_exchange(MPU_AREA);

    return 1;
}
