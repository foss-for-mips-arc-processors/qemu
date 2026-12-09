/*
 * A kernel store to a read-only region raises EV_ProtV
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(0, MPU_AREA, MPU_MIN_REGION_SIZE, MPU_KR);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_STORE, MPU_AREA + 4, 0);
    mpu_store(MPU_AREA + 4);

    return 1;
}
