/*
 * Kernel mode gets the user permissions: a kernel load from a region with
 * UR only completes
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(0, MPU_AREA, MPU_MIN_REGION_SIZE, MPU_UR);
    mpu_enable(MPU_ALL);

    mpu_load(MPU_AREA);

    return 0;
}
