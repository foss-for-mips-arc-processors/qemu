/*
 * A user load from a region with UR completes
 */

#include "mpu_lib.h"

static void user(void)
{
    mpu_load(MPU_AREA);
    mpu_user_end();
}

int main(void)
{
    mpu_init();
    mpu_set_region(0, MPU_AREA, MPU_MIN_REGION_SIZE, MPU_UR);
    mpu_enable(MPU_ALL);

    mpu_expect_privv();
    mpu_run_user(user);
}
