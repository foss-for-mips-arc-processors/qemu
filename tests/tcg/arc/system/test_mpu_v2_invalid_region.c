/*
 * A region without the valid bit is skipped, even with a higher priority
 */

#include "mpu_lib.h"

int main(void)
{
    /* SIZE 0xA: 2 KB */
    uint32_t rdp = FIELD_DP32(MPU_ALL, AUX_MPU_RDP, SIZE_LO, 2);

    rdp = FIELD_DP32(rdp, AUX_MPU_RDP, SIZE_HI, 2);

    mpu_init();
    mpu_set_region_raw(0, MPU_AREA, rdp);
    mpu_set_region(1, MPU_AREA, MPU_AREA_SIZE, MPU_KR);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_STORE, MPU_AREA, 1);
    mpu_store(MPU_AREA);

    return 1;
}
