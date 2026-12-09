/*
 * MPU version 3: the word right after a 32-byte region does not belong to it
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t base = MPU_AREA + 0x40;

    mpu_init();
    mpu_set_region(0, base, 32, MPU_NONE);
    mpu_enable(MPU_ALL);

    mpu_load(base + 32);

    return 0;
}
