/*
 * A jump to a region without an execute permission raises EV_ProtV
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(0, MPU_AREA, MPU_MIN_REGION_SIZE, MPU_KR | MPU_KW);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_EXECUTE, MPU_AREA + 2, 0);
    mpu_execute(MPU_AREA + 2);

    return 1;
}
