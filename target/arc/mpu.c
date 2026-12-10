#include "qemu/osdep.h"
#include "qemu/log.h"
#include "cpu.h"
#include "aux.h"
#include "mpu.h"
#include "exec/cputlb.h"
#include "exec/target_page.h"

/*
 * Memory protection unit, versions 2 and 3.
 *
 * Only the version 2 and 3 features are modeled: up to 16 regions, the
 * minimum region size 2 KB (v2) and 32 B (v3).
 *
 * Regions may overlap. The lowest-numbered enabled region that contains an
 * address decides its permissions. An address outside all enabled regions
 * gets the default permissions from MPU_EN.
 */

static uint32_t arc_mpu_num_regions(CPUARCState *env)
{
    return env_archcpu(env)->cfg.mpu_num_regions;
}

static uint32_t arc_mpu_version(CPUARCState *env)
{
    return env_archcpu(env)->cfg.mpu_version;
}

/* MPU_ECR.MR value when no region contains the address */
#define ARC_MPU_MR_NO_REGION 0xFF

/* User and kernel permission bits; MPU_EN uses the same bit positions */
#define ARC_MPU_PERM_MASK (R_AUX_MPU_RDP_UE_MASK | R_AUX_MPU_RDP_UW_MASK | \
                           R_AUX_MPU_RDP_UR_MASK | R_AUX_MPU_RDP_KE_MASK | \
                           R_AUX_MPU_RDP_KW_MASK | R_AUX_MPU_RDP_KR_MASK)

/* Bits that software can write; the others are reserved and read as zero */
#define ARC_MPU_EN_WRITE_MASK (ARC_MPU_PERM_MASK | R_AUX_MPU_EN_EN_MASK)
#define ARC_MPU_RDP_WRITE_MASK (ARC_MPU_PERM_MASK | R_AUX_MPU_RDP_SIZE_LO_MASK | \
                                R_AUX_MPU_RDP_SIZE_HI_MASK)

bool arc_mpu_is_valid_version(uint32_t version)
{
    return version == ARC_MPU_BUILD_VERSION_2 || version == ARC_MPU_BUILD_VERSION_3;
}

/* 0 is no MPU, the other counts are the ones of the MPU_BUILD description */
bool arc_mpu_is_valid_region_count(uint32_t num_regions)
{
    switch (num_regions) {
    case 0:
    case 1:
    case 2:
    case 4:
    case 8:
    case 16:
        return true;
    default:
        return false;
    }
}

target_ulong arc_mpu_build_read(CPUARCState *env, uintptr_t retaddr)
{
    uint32_t num_regions = arc_mpu_num_regions(env);
    uint32_t build = 0;

    /* Without an MPU the whole register reads as zero */
    if (num_regions == 0) {
        return 0;
    }

    build = FIELD_DP32(build, AUX_MPU_BUILD, VERSION, arc_mpu_version(env));
    build = FIELD_DP32(build, AUX_MPU_BUILD, REGIONS, num_regions);

    return build;
}

bool arc_mpu_is_enabled(CPUARCState *env)
{
    return FIELD_EX32(env->aux_mpu_en, AUX_MPU_EN, EN);
}

void arc_mpu_reset(CPUARCState *env)
{
    env->aux_mpu_ecr = FIELD_DP32(0, AUX_MPU_ECR, EC_CODE,
                                  ARC_EXCP_CLASS_PROTECTION_VIOLATION);
}

typedef struct {
    bool valid;
    target_ulong base;
    target_ulong base_mask; /* The mask for a region start*/
    target_ulong size; /* For the largest size it holds (target_ulong)-1 */
} arc_mpu_region_t;

static arc_mpu_region_t arc_mpu_read_region(CPUARCState *env, uint32_t region)
{
    arc_mpu_region_t r;
    uint32_t size_code;
    uint32_t min_size_code;
    target_ulong rdb = env->aux_mpu_rdb[region];
    uint32_t rdp = env->aux_mpu_rdp[region];

    /*
    * The region size is 2^(SIZE + 1) bytes. Reserved codes and sizes below the
    * minimum are treated as the minimum size. The minimum is 2 KB (SIZE 0xA) for
    * version 2 and 32 bytes (SIZE 0x4) for version 3.
    */
    size_code = (FIELD_EX32(rdp, AUX_MPU_RDP, SIZE_HI) << 2) |
                 FIELD_EX32(rdp, AUX_MPU_RDP, SIZE_LO);
    min_size_code = arc_mpu_version(env) == ARC_MPU_BUILD_VERSION_2 ? 0xA : 0x4;

    if (size_code < min_size_code) {
        size_code = min_size_code;
    }

    if (size_code + 1 >= TARGET_LONG_BITS) {
        r.base_mask = 0;
        r.size = (target_ulong)-1;
    } else {
        r.base_mask = ~(((target_ulong)1 << (size_code + 1)) - 1);
        r.size = (target_ulong)1 << (size_code + 1);
    }

    /* The base address is aligned down to the region size */
    r.base = rdb & r.base_mask;

    r.valid = FIELD_EX64(rdb, AUX_MPU_RDB, V);

    return r;
}

/*
 * Returns the number of the highest-priority (lowest-numbered) enabled region
 * that contains addr, or -1 if no region does.
 */
static int arc_mpu_find_region(CPUARCState *env, target_ulong addr)
{
    uint32_t num_regions = arc_mpu_num_regions(env);

    for (uint32_t i = 0; i < num_regions; i++) {
        arc_mpu_region_t region = arc_mpu_read_region(env, i);

        if (region.valid && (addr & region.base_mask) == region.base) {
            return i;
        }
    }

    return -1;
}

/*
 * Kernel mode gets user permissions as well as kernel-only ones, so a kernel
 * access is allowed when either bit is set.
 */
static bool arc_mpu_perm_allows(uint32_t perms, MMUAccessType access_type, bool user)
{
    uint32_t user_perm;
    uint32_t kernel_perm;

    switch (access_type) {
    case MMU_INST_FETCH:
        user_perm = R_AUX_MPU_RDP_UE_MASK;
        kernel_perm = R_AUX_MPU_RDP_KE_MASK;
        break;
    case MMU_DATA_LOAD:
        user_perm = R_AUX_MPU_RDP_UR_MASK;
        kernel_perm = R_AUX_MPU_RDP_KR_MASK;
        break;
    case MMU_DATA_STORE:
        user_perm = R_AUX_MPU_RDP_UW_MASK;
        kernel_perm = R_AUX_MPU_RDP_KW_MASK;
        break;
    default:
        g_assert_not_reached();
    }

    if (user) {
        return perms & user_perm;
    } else {
        /* Kernel mode gets user permissions as well as kernel-only ones */
        return (perms & user_perm) || (perms & kernel_perm);
    }
}

static G_NORETURN void arc_mpu_raise(CPUARCState *env, target_ulong addr,
                                     MMUAccessType access_type, bool rmw,
                                     int region, uintptr_t retaddr)
{
    uint32_t mr = (region < 0) ? ARC_MPU_MR_NO_REGION : region;
    ARCException excp;
    uint32_t vt;

    switch (access_type) {
    case MMU_DATA_LOAD:
        if (rmw) {
            excp = ARC_EXCP_PROTV_RMW;
            vt = ARC_MPU_VIOLATION_RMW;
        } else {
            excp = ARC_EXCP_PROTV_LD;
            vt = ARC_MPU_VIOLATION_READ;
        }
        break;
    case MMU_DATA_STORE:
        if (rmw) {
            excp = ARC_EXCP_PROTV_RMW;
            vt = ARC_MPU_VIOLATION_RMW;
        } else {
            excp = ARC_EXCP_PROTV_ST;
            vt = ARC_MPU_VIOLATION_WRITE;
        }
        break;
    case MMU_INST_FETCH:
        excp = ARC_EXCP_PROTV_EX;
        vt = ARC_MPU_VIOLATION_EXECUTE;
        break;
    default:
        g_assert_not_reached();
    }

    env->aux_mpu_ecr = FIELD_DP32(0, AUX_MPU_ECR, EC_CODE,
                                  ARC_EXCP_CLASS_PROTECTION_VIOLATION);
    env->aux_mpu_ecr = FIELD_DP32(env->aux_mpu_ecr, AUX_MPU_ECR, VT, vt);
    env->aux_mpu_ecr = FIELD_DP32(env->aux_mpu_ecr, AUX_MPU_ECR, MR, mr);
    env->excp_mem_addr = addr;

    qemu_log_mask(CPU_LOG_MMU,
                  "arc: mpu: protection violation: vaddr=0x" TARGET_FMT_lx
                  " region=%d vt=%u\n", addr, mr, vt);

    arc_raise_exception(env, excp, ARC_EXCP_PROTV_PARAM_MPU, retaddr);
}

/*
 * Regions are aligned to their size, so a region of a target page or more
 * either covers the whole page or misses it. The page has the same
 * permissions everywhere unless a smaller region starts inside it.
 */
static bool arc_mpu_page_is_uniform(CPUARCState *env, vaddr page)
{
    uint32_t num_regions = arc_mpu_num_regions(env);

    for (uint32_t i = 0; i < num_regions; i++) {
        arc_mpu_region_t region = arc_mpu_read_region(env, i);

        if (region.valid && region.size < TARGET_PAGE_SIZE &&
            (region.base & TARGET_PAGE_MASK) == page) {
            return false;
        }
    }

    return true;
}

/*
 * Must be called only when the MPU is enabled.
 *
 * TODO: MPU checks only the first byte of an access. However, when a border
 * of regions is also a border of two QEMU pages, an access that crosses it
 * is checked in both pages, so QEMU raises EV_ProtV for the second page.
 * See tests/tcg/arc/system/test_mpu_v2_cross_page.c.
 */
bool arc_mpu_tlb_fill(CPUState *cs, vaddr address, MMUAccessType access_type,
                      int mmu_idx, bool probe, uintptr_t retaddr)
{
    CPUARCState *env = cpu_env(cs);
    bool user = (mmu_idx == MMU_USER_IDX);
    int region = arc_mpu_find_region(env, address);
    uint32_t perms = (region < 0) ? env->aux_mpu_en : env->aux_mpu_rdp[region];
    bool allowed = arc_mpu_perm_allows(perms, access_type, user);
    vaddr page = address & TARGET_PAGE_MASK;
    int page_prot = 0;
    vaddr page_size;

    g_assert(arc_mpu_is_enabled(env));

    /*
     * EX is a load and a store for QEMU, and each of them is checked with
     * its own permission: without MTTCG TCG emits a load and then a store,
     * with MTTCG atomic_mmu_lookup() fills the TLB for the store and then
     * for the load if the page has no read permission. Whichever of them is
     * denied is a read-modify-write violation of EX. This relies on the
     * page permissions below being the real ones.
     */
    if (!allowed) {
        if (probe) {
            return false;
        }

        arc_mpu_raise(env, address, access_type,
                      arc_access_is_rmw(cs, access_type, retaddr),
                      region, retaddr);
    }

    /* Gather a protection schema for the page */
    if (arc_mpu_perm_allows(perms, MMU_DATA_LOAD, user)) {
        page_prot |= PAGE_READ;
    }

    if (arc_mpu_perm_allows(perms, MMU_DATA_STORE, user)) {
        page_prot |= PAGE_WRITE;
    }

    if (arc_mpu_perm_allows(perms, MMU_INST_FETCH, user)) {
        page_prot |= PAGE_EXEC;
    }

    /*
     * If the QEMU page resides in a region entirely, then cache it.
     * If it spans multiple regions, then do not cache it.
     */
    page_size = arc_mpu_page_is_uniform(env, page) ? TARGET_PAGE_SIZE : 1;

    tlb_set_page(cs, page, page, page_prot, mmu_idx, page_size);

    return true;
}

/* Without an MPU only MPU_BUILD exists, the other registers are illegal */
static void arc_mpu_check_present(CPUARCState *env, const char *name, uintptr_t retaddr)
{
    if (arc_mpu_num_regions(env) == 0) {
        qemu_log_mask(LOG_GUEST_ERROR, "arc: mpu: %s without an MPU\n", name);
        arc_raise_exception(env, ARC_EXCP_ILLEGAL_INSTRUCTION, 0, retaddr);
    }
}

/* Programming a region that is not configured raises an instruction error */
static void arc_mpu_check_region(CPUARCState *env, const char *name, uint32_t region,
                                 uintptr_t retaddr)
{
    if (region >= arc_mpu_num_regions(env)) {
        qemu_log_mask(LOG_GUEST_ERROR, "arc: mpu: %s%u: region is not configured\n",
                      name, region);
        arc_raise_exception(env, ARC_EXCP_ILLEGAL_INSTRUCTION, 0, retaddr);
    }
}

target_ulong arc_mpu_en_read(CPUARCState *env, uintptr_t retaddr)
{
    arc_mpu_check_present(env, "MPU_EN", retaddr);
    return env->aux_mpu_en;
}

void arc_mpu_en_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_mpu_check_present(env, "MPU_EN", retaddr);
    env->aux_mpu_en = value & ARC_MPU_EN_WRITE_MASK;
    tlb_flush(env_cpu(env));
}

target_ulong arc_mpu_ecr_read(CPUARCState *env, uintptr_t retaddr)
{
    arc_mpu_check_present(env, "MPU_ECR", retaddr);
    return env->aux_mpu_ecr;
}

target_ulong arc_mpu_rdb_read(CPUARCState *env, uint32_t region, uintptr_t retaddr)
{
    arc_mpu_check_region(env, "MPU_RDB", region, retaddr);
    return env->aux_mpu_rdb[region];
}

void arc_mpu_rdb_write(CPUARCState *env, uint32_t region, target_ulong value,
                       uintptr_t retaddr)
{
    target_ulong rdb = value & R_AUX_MPU_RDB_V_MASK;

    arc_mpu_check_region(env, "MPU_RDB", region, retaddr);

    if (arc_mpu_version(env) == ARC_MPU_BUILD_VERSION_2) {
        rdb |= value & ((target_ulong)-1 << R_AUX_MPU_RDB_BASE_ADDRESS_V2_SHIFT);
    } else {
        rdb |= value & ((target_ulong)-1 << R_AUX_MPU_RDB_BASE_ADDRESS_V3_SHIFT);
    }

    env->aux_mpu_rdb[region] = rdb;

    tlb_flush(env_cpu(env));
}

target_ulong arc_mpu_rdp_read(CPUARCState *env, uint32_t region, uintptr_t retaddr)
{
    arc_mpu_check_region(env, "MPU_RDP", region, retaddr);
    return env->aux_mpu_rdp[region];
}

void arc_mpu_rdp_write(CPUARCState *env, uint32_t region, target_ulong value,
                       uintptr_t retaddr)
{
    arc_mpu_check_region(env, "MPU_RDP", region, retaddr);
    env->aux_mpu_rdp[region] = value & ARC_MPU_RDP_WRITE_MASK;
    tlb_flush(env_cpu(env));
}
