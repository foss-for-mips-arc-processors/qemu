/*
 * An unaligned load that starts before a region and ends in it - succeeds:
 * the MPU checks only its first byte. The border is inside a target page
 * of QEMU. HS only, EM has no unaligned accesses.
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t base = MPU_AREA + 0x800;

    mpu_init();
    mpu_set_region(0, base, MPU_MIN_REGION_SIZE, MPU_NONE);
    mpu_enable(MPU_ALL);

    mpu_load(base - 2);

    return 0;
}
