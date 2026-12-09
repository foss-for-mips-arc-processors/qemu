/*
 * The word right after a region does not belong to it
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t base = MPU_AREA + 0x800;

    mpu_init();
    mpu_set_region(0, base, MPU_MIN_REGION_SIZE, MPU_NONE);
    mpu_enable(MPU_ALL);

    mpu_load(base + MPU_MIN_REGION_SIZE);

    return 0;
}
