/*
 * A size below the minimum is 2 KB: SIZE 0x4 (32 bytes) covers 2 KB
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t base = MPU_AREA + 0x800;
    uint32_t rdp = FIELD_DP32(MPU_NONE, AUX_MPU_RDP, SIZE_HI, 1);
    uint32_t addr = base + MPU_MIN_REGION_SIZE - 4;

    mpu_init();
    mpu_set_region_raw(0, FIELD_DP32(base, AUX_MPU_RDB, V, 1), rdp);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_LOAD, addr, 0);
    mpu_load(addr);

    return 1;
}
