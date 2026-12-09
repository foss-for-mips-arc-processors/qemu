#ifndef ARC_CPU_AUX_MPU_H
#define ARC_CPU_AUX_MPU_H

/*
 * Memory Protection Unit registers
 */
#define ARC_AUX_REGNUM_MPU_BUILD 0x06D
#define ARC_AUX_REGNUM_MPU_EN    0x409
#define ARC_AUX_REGNUM_MPU_ECR   0x420
#define ARC_AUX_REGNUM_MPU_RDB0  0x422
#define ARC_AUX_REGNUM_MPU_LAST  0x441

/*
 * MPU build configuration register
 * MPU_BUILD, 0x6D, R
 *
 *     VERSION[7:0] - MPU version
 *     REGIONS[15:8] - number of regions, 0 when there is no MPU
 */

FIELD(AUX_MPU_BUILD, VERSION, 0, 8)
FIELD(AUX_MPU_BUILD, REGIONS, 8, 8)

#define ARC_MPU_BUILD_VERSION_2 0x2
#define ARC_MPU_BUILD_VERSION_3 0x3
#define ARC_MPU_BUILD_REGIONS_MAX 16

/*
 * MPU enable register
 * MPU_EN, 0x409, RW
 *
 *     UE[3], UW[4], UR[5] - default user permissions (execute, write, read)
 *     KE[6], KW[7], KR[8] - default kernel-only permissions (execute, write, read)
 *     EN[30] - MPU enable
 */

FIELD(AUX_MPU_EN, UE, 3, 1)
FIELD(AUX_MPU_EN, UW, 4, 1)
FIELD(AUX_MPU_EN, UR, 5, 1)
FIELD(AUX_MPU_EN, KE, 6, 1)
FIELD(AUX_MPU_EN, KW, 7, 1)
FIELD(AUX_MPU_EN, KR, 8, 1)
FIELD(AUX_MPU_EN, EN, 30, 1)

/*
 * MPU exception cause register
 * MPU_ECR, 0x420, R
 *
 *     MR[7:0] - region that caused the violation, 0xFF if no region matched
 *     VT[9:8] - access type: 0 execute, 1 read, 2 write
 *     EC_CODE[31:16] - exception vector number, 0x6 for EV_ProtV
 */

FIELD(AUX_MPU_ECR, MR, 0, 8)
FIELD(AUX_MPU_ECR, VT, 8, 2)
FIELD(AUX_MPU_ECR, EC_CODE, 16, 16)

typedef enum {
    ARC_MPU_VIOLATION_EXECUTE = 0,
    ARC_MPU_VIOLATION_READ = 1,
    ARC_MPU_VIOLATION_WRITE = 2,
    ARC_MPU_VIOLATION_RMW = 3
} ARCMPUViolationType;

/*
 * MPU region descriptor base register
 * MPU_RDBn, 0x422 + 2n, RW
 *
 *     V[0] - region is valid (enabled)
 *     BASE_ADDRESS_V2[31:11] - base address for version 2, aligned to the
 *                              region size
 *     BASE_ADDRESS_V3[31:5] - the same for version 3
 */

FIELD(AUX_MPU_RDB, V, 0, 1)
FIELD(AUX_MPU_RDB, BASE_ADDRESS_V2, 11, 21)
FIELD(AUX_MPU_RDB, BASE_ADDRESS_V3,  5, 27)

/*
 * MPU region descriptor permissions register
 * MPU_RDPn, 0x423 + 2n, RW
 *
 *     UE[3], UW[4], UR[5] - user permissions (execute, write, read)
 *     KE[6], KW[7], KR[8] - kernel-only permissions (execute, write, read)
 *     SIZE[11:9] and SIZE[1:0] - region size is 2^(SIZE + 1) bytes
 *
 * Sizes below the minimum use the minimum: 2 KB for version 2, 32 bytes for
 * version 3.
 */

FIELD(AUX_MPU_RDP, UE, 3, 1)
FIELD(AUX_MPU_RDP, UW, 4, 1)
FIELD(AUX_MPU_RDP, UR, 5, 1)
FIELD(AUX_MPU_RDP, KE, 6, 1)
FIELD(AUX_MPU_RDP, KW, 7, 1)
FIELD(AUX_MPU_RDP, KR, 8, 1)
FIELD(AUX_MPU_RDP, SIZE_LO, 0, 2)
FIELD(AUX_MPU_RDP, SIZE_HI, 9, 3)

#endif
