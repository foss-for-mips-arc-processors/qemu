/*
 * Without MPU_EN.EN the regions do not apply
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(0, MPU_AREA, MPU_MIN_REGION_SIZE, MPU_NONE);
    mpu_aux_write(ARC_AUX_REGNUM_MPU_EN, MPU_NONE);

    mpu_load(MPU_AREA);

    return 0;
}
