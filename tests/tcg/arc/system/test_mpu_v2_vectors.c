/*
 * Vectors are fetched in instruction space: the exception vector table needs
 * only an execute permission. The table is in region 0, which has KE only.
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(0, (uint32_t)mpu_vector_table, MPU_MIN_REGION_SIZE, MPU_KE);
    mpu_set_region(1, MPU_AREA, MPU_MIN_REGION_SIZE, MPU_NONE);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_LOAD, MPU_AREA, 1);
    mpu_load(MPU_AREA);

    return 1;
}
