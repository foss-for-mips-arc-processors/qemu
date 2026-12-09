/*
 * Outside all regions the default permissions of MPU_EN apply: MPU_ECR.MR is
 * 0xff for a violation. The program region keeps the program accessible.
 */

#include "mpu_lib.h"

/* Outside the program, see kernel.ld */
#define OUTSIDE 0x90000000u

int main(void)
{
    mpu_init();
    mpu_set_program_region();
    mpu_enable(MPU_KE | MPU_KW);

    mpu_expect_protv(MPU_LOAD, OUTSIDE, MPU_MR_NONE);
    mpu_load(OUTSIDE);

    return 1;
}
