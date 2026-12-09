/*
 * MPU version 2: MPU_RDBn keeps the valid bit and the base address bits
 * [31:11], the other bits read as 0
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region_raw(0, ~0u, 0);

    return mpu_aux_read(ARC_AUX_REGNUM_MPU_RDB0) !=
           (R_AUX_MPU_RDB_BASE_ADDRESS_V2_MASK | R_AUX_MPU_RDB_V_MASK);
}
