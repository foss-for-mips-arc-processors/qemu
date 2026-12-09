/*
 * The last word of a region belongs to it
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t base = MPU_AREA + 0x800;
    uint32_t addr = base + MPU_MIN_REGION_SIZE - 4;

    mpu_init();
    mpu_set_region(0, base, MPU_MIN_REGION_SIZE, MPU_NONE);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_LOAD, addr, 0);
    mpu_load(addr);

    return 1;
}
