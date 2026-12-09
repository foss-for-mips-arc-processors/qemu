/*
 * Overlapping regions: the lower-numbered region decides. Region 2 inside
 * region 5 allows what region 5 denies.
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(2, MPU_AREA + 0x2000, MPU_MIN_REGION_SIZE, MPU_ALL);
    mpu_set_region(5, MPU_AREA, MPU_AREA_SIZE, MPU_NONE);
    mpu_enable(MPU_ALL);

    mpu_store(MPU_AREA + 0x2000);

    return 0;
}
