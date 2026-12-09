/*
 * MPU version 3: a reserved size is the minimum, 32 bytes: SIZE 0 at
 * MPU_AREA + 0x40 does not cover MPU_AREA + 0x60
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t base = MPU_AREA + 0x40;

    mpu_init();
    mpu_set_region_raw(0, FIELD_DP32(base, AUX_MPU_RDB, V, 1), MPU_NONE);
    mpu_enable(MPU_ALL);

    mpu_load(base + 32);

    return 0;
}
