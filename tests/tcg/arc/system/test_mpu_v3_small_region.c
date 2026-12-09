/*
 * MPU version 3: the last word of a 32-byte region belongs to it
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t base = MPU_AREA + 0x40;

    mpu_init();
    mpu_set_region(0, base, 32, MPU_NONE);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_LOAD, base + 28, 0);
    mpu_load(base + 28);

    return 1;
}
