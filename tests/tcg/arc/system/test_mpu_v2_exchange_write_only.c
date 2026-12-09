/*
 * EX in a write-only region raises a read-modify-write EV_ProtV: EX needs the
 * read permission too. QEMU runs EX as a load and a store, so here the load
 * raises it.
 */

#include "mpu_lib.h"

int main(void)
{
    mpu_init();
    mpu_set_region(0, MPU_AREA, MPU_MIN_REGION_SIZE, MPU_KW);
    mpu_enable(MPU_ALL);

    mpu_expect_protv(MPU_EXCHANGE, MPU_AREA, 0);
    mpu_exchange(MPU_AREA);

    return 1;
}
