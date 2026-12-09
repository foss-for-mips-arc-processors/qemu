/*
 * Overlapping regions: the lower-numbered region decides. Region 0 inside
 * region 1 denies.
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(0, MPU_AREA + 0x2000, MPU_MIN_REGION_SIZE, MPU_NONE);
    mpu_set_region(1, MPU_AREA, MPU_AREA_SIZE, MPU_ALL);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_LOAD, MPU_AREA + 0x2000, 0);
    mpu_load(MPU_AREA + 0x2000);

    return 1;
}
