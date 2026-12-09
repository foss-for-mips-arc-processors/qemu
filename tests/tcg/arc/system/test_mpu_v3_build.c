/*
 * MPU_BUILD reports MPU version 3 with 16 regions
 */

#include "mpu_lib.h"

int main(void)
{
    uint32_t build = mpu_aux_read(ARC_AUX_REGNUM_MPU_BUILD);

    return !(FIELD_EX32(build, AUX_MPU_BUILD, VERSION) == ARC_MPU_BUILD_VERSION_3 &&
             FIELD_EX32(build, AUX_MPU_BUILD, REGIONS) == 16);
}
