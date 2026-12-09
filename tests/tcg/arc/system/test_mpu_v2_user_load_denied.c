/*
 * A user load from a kernel-only region raises EV_ProtV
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
    mpu_set_region(0, MPU_AREA, MPU_MIN_REGION_SIZE, MPU_KE | MPU_KW | MPU_KR);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_LOAD, MPU_AREA, 0);
    mpu_run_user(user);
}
