/*
 * A base that is not aligned to the size is aligned down: an 8 KB region
 * at MPU_AREA + 0x2800 starts at MPU_AREA + 0x2000
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t rdp = FIELD_DP32(MPU_NONE, AUX_MPU_RDP, SIZE_HI, 3);   /* 0xC: 8 KB */
    uint32_t rdb = FIELD_DP32(MPU_AREA + 0x2800, AUX_MPU_RDB, V, 1);

    mpu_init();
    mpu_set_region_raw(0, rdb, rdp);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_LOAD, MPU_AREA + 0x2000, 0);
    mpu_load(MPU_AREA + 0x2000);

    return 1;
}
