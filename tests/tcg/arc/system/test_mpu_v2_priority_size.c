/*
 * Overlapping regions: the number decides, not the size. Region 1 hides
 * region 3 inside it.
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(1, MPU_AREA, MPU_AREA_SIZE, MPU_NONE);
    mpu_set_region(3, MPU_AREA + 0x2000, MPU_MIN_REGION_SIZE, MPU_ALL);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_LOAD, MPU_AREA + 0x2000, 1);
    mpu_load(MPU_AREA + 0x2000);

    return 1;
}
