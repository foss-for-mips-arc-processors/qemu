#include "qemu/osdep.h"
#include "qemu/log.h"
#include "qemu/bitops.h"
#include "exec/cputlb.h"
#include "exec/cpu-common.h"
#include "exec/page-protection.h"
#include "exec/target_page.h"
#include "system/memory.h"
#include "cpu.h"
#include "mmu.h"

typedef enum {
    ARC_MMU_TYPE_V32     = 0x0,
    ARC_MMU_TYPE_V48_4K  = 0x1,
    ARC_MMU_TYPE_V48_16K = 0x2,
    ARC_MMU_TYPE_V48_64K = 0x3,
    ARC_MMU_TYPE_END
} ARCMMUType;

typedef enum {
    ARC_MMU_TABLE_SIZE_V48_16 = 16,
    ARC_MMU_TABLE_SIZE_V48_25 = 25
} ARCMMUTableSize;

typedef enum {
    ARC_MMU_REGION_RTP0,
    ARC_MMU_REGION_RTP1,
    ARC_MMU_REGION_HOLE
} ARCMMURegion;

/*
 * Page-table geometry of each MMU type. All of it follows from the
 * granule (page size):
 *
 *   - A table is one granule of 8-byte PTEs, so each level indexes
 *     stride = granule_bits - 3 bits of the virtual address.
 *   - The virtual address has va_bits = TARGET_LONG_BITS - TSZ bits. The
 *     walk ends at last_level and takes as many levels as needed to cover
 *     va_bits - granule_bits; the first one indexes the remaining bits.
 *   - The root table is as large as its index needs, and RTP holds its
 *     address aligned to that size. Every next-level table is aligned to
 *     the granule.
 *   - A leaf PTE maps all the address bits below its own index: the page
 *     at last_level, or a block at a level from block_levels.
 *
 * V32:     2-9-9-12,       L2 2M blocks.           TSZ 0..7, TSZ>=2 skips L1.
 * V48-4K:  9-9-9-9-12,     L2 1G and L3 2M blocks. TSZ=25 skips L1.
 * V48-16K: 1-11-11-11-14,  L3 32M blocks.          TSZ=25 skips L1 (L2 keeps 3).
 * V48-64K: 6-13-13-16,     L2 512M blocks, no L4.  TSZ=25 skips L1 (L2 keeps 10).
 */
typedef struct {
    uint8_t granule_bits;
    uint8_t pa_bits;
    uint8_t last_level;
    uint8_t block_levels;   /* BIT(n): level n may hold block PTEs */
} ARCMMUGeometry;

static const ARCMMUGeometry arc_mmu_geometry[] = {
    [ARC_MMU_TYPE_V32]     = { .granule_bits = 12, .pa_bits = 40, .last_level = 3, .block_levels = BIT(2) },
    [ARC_MMU_TYPE_V48_4K]  = { .granule_bits = 12, .pa_bits = 48, .last_level = 4, .block_levels = BIT(2) | BIT(3) },
    [ARC_MMU_TYPE_V48_16K] = { .granule_bits = 14, .pa_bits = 48, .last_level = 4, .block_levels = BIT(3) },
    [ARC_MMU_TYPE_V48_64K] = { .granule_bits = 16, .pa_bits = 48, .last_level = 3, .block_levels = BIT(2) },
};

/* APnxt, UXNnxt and KXNnxt: restrictions a table PTE puts on later levels */
#define ARC_MMU_PTE_TABLE_NXT_MASK (R_ARC_MMU_PTE_TABLE_KXN_NXT_MASK | \
                                    R_ARC_MMU_PTE_TABLE_UXN_NXT_MASK | \
                                    R_ARC_MMU_PTE_TABLE_AP_NXT_MASK)

static ARCMMUType arc_mmu_get_type(CPUARCState *env)
{
    ARCMMUType type = FIELD_EX32(env_archcpu(env)->aux_mmu_build,
                                 AUX_MMU_BUILD, TYPE);

    g_assert(type < ARC_MMU_TYPE_END);
#ifdef TARGET_ARCV3_32
    g_assert(type == ARC_MMU_TYPE_V32);
#else
    g_assert(type > ARC_MMU_TYPE_V32 && type <= ARC_MMU_TYPE_V48_64K);
#endif

    return type;
}

static uint32_t arc_mmu_sanitize_tsz(ARCMMUType type, uint32_t tsz)
{
    switch (type) {
    case ARC_MMU_TYPE_V32:
        /* TODO: How to treat T0SZ and T1SZ overflow? */
        if (tsz > 7) {
            qemu_log_mask(CPU_LOG_MMU, "T0SZ or T1SZ value is more than 7 for MMUv32\n");
            g_assert_not_reached();
        }
        return tsz;
    case ARC_MMU_TYPE_V48_4K:
    case ARC_MMU_TYPE_V48_16K:
    case ARC_MMU_TYPE_V48_64K:
        if (tsz != ARC_MMU_TABLE_SIZE_V48_16 && tsz != ARC_MMU_TABLE_SIZE_V48_25) {
            return ARC_MMU_TABLE_SIZE_V48_16;
        }
        return tsz;
    default:
        g_assert_not_reached();
    }
}

/*
 * RTP1 covers the addresses whose top T1SZ bits are all ones, and RTP0
 * the addresses whose top T0SZ bits are all zeros. The rest is a hole.
 * A zero TSZ, possible only on MMUv32, makes its table cover everything
 * the other table does not take, so there is no hole.
 */
static ARCMMURegion arc_mmu_get_region(target_ulong addr, uint32_t t0sz, uint32_t t1sz)
{
    if (t1sz != 0 &&
        extract64(addr, TARGET_LONG_BITS - t1sz, t1sz) == MAKE_64BIT_MASK(0, t1sz)) {
        return ARC_MMU_REGION_RTP1;
    }

    if (t0sz == 0 || extract64(addr, TARGET_LONG_BITS - t0sz, t0sz) == 0) {
        return ARC_MMU_REGION_RTP0;
    }

    if (t1sz == 0) {
        return ARC_MMU_REGION_RTP1;
    }

    return ARC_MMU_REGION_HOLE;
}

/*
 * A table or output address in an RTP or PTE word: bits [pa_bits-1:shift]
 * of the word are the same bits of the physical address. MMUv32 uses a
 * 40-bit PA and MMUv48 a 48-bit PA. MMUv52 is not supported.
 */
static hwaddr arc_mmu_extract_addr(uint64_t raw, unsigned shift, unsigned pa_bits)
{
    return raw & MAKE_64BIT_MASK(shift, pa_bits - shift);
}

/*
 * QEMU protection flags of a leaf PTE. nxt holds the APnxt, UXNnxt
 * and KXNnxt bits of all the table PTEs of the walk, OR-ed together.
 *
 * AP bit 0 marks a user page, AP bit 1 a read-only page. APnxt bit 0
 * forbids user accesses, APnxt bit 1 forbids writes.
 */
static int arc_mmu_leaf_prot(CPUARCState *env, uint64_t pte, uint64_t nxt, bool user)
{
    unsigned ap = FIELD_EX64(pte, ARC_MMU_PTE_BLOCK, AP);
    unsigned ap_nxt = FIELD_EX64(nxt, ARC_MMU_PTE_TABLE, AP_NXT);
    bool kxn = FIELD_EX64(pte, ARC_MMU_PTE_BLOCK, KXN) ||
               FIELD_EX64(nxt, ARC_MMU_PTE_TABLE, KXN_NXT);
    bool uxn = FIELD_EX64(pte, ARC_MMU_PTE_BLOCK, UXN) ||
               FIELD_EX64(nxt, ARC_MMU_PTE_TABLE, UXN_NXT);
    bool ku = FIELD_EX32(env->aux_mmu_ctrl, AUX_MMU_CTRL, KU);
    bool wx = FIELD_EX32(env->aux_mmu_ctrl, AUX_MMU_CTRL, WX);

    bool user_page = ap & 1;
    bool read_only = (ap & 2) || (ap_nxt & 2);

    /* MMU_CTRL.KU lets the kernel access user pages */
    bool kernel_read = !user_page || ku;
    bool kernel_write = kernel_read && !read_only;
    bool user_read = user_page && !(ap_nxt & 1);
    bool user_write = user_read && !read_only;

    /*
     * Without MMU_CTRL.WX, a page writable in some mode cannot be executed
     * in that mode or a more privileged one.
     */
    bool user_exec = !uxn && (wx || !user_write);
    bool kernel_exec = !kxn && (wx || !(kernel_write || user_write));

    bool read = user ? user_read : kernel_read;
    bool write = user ? user_write : kernel_write;
    bool exec = user ? user_exec : kernel_exec;

    return (read ? PAGE_READ : 0) | (write ? PAGE_WRITE : 0) | (exec ? PAGE_EXEC : 0);
}

static bool arc_mmu_access_ok(int prot, MMUAccessType type)
{
    switch (type) {
    case MMU_DATA_LOAD:
        return prot & PAGE_READ;
    case MMU_DATA_STORE:
        return prot & PAGE_WRITE;
    case MMU_INST_FETCH:
        return prot & PAGE_EXEC;
    default:
        g_assert_not_reached();
    }
}

static void arc_mmu_set_fault_sts(CPUARCState *env, bool debug, uint32_t level)
{
    /* Debug translations must not change CPU state */
    if (!debug) {
        env->aux_mmu_fault_sts = level;
    }
}

static ARCMMUTranslateResult arc_mmu_walk(CPUARCState *env, const ARCMMUGeometry *geo,
                                          uint32_t tsz, uint64_t rtp, target_ulong vaddr,
                                          MMUAccessType type, bool user, bool debug,
                                          hwaddr *paddr, int *prot)
{
    unsigned va_bits = TARGET_LONG_BITS - tsz;
    unsigned stride = geo->granule_bits - 3;
    unsigned nlevels = DIV_ROUND_UP(va_bits - geo->granule_bits, stride);
    unsigned level = geo->last_level - nlevels + 1;
    unsigned bits = va_bits - geo->granule_bits - (nlevels - 1) * stride;
    unsigned remain = va_bits;
    hwaddr table = arc_mmu_extract_addr(rtp, bits + 3, geo->pa_bits);
    uint64_t nxt = 0;

    qemu_log_mask(CPU_LOG_MMU, "arc: mmu: walk root=0x%" HWADDR_PRIx "\n", table);

    for (;; level++, bits = stride) {
        unsigned index;
        hwaddr pte_addr;
        MemTxResult tx;
        uint64_t pte;
        unsigned pte_type;
        bool is_page;
        bool is_block;

        remain -= bits;
        index = extract64(vaddr, remain, bits);
        pte_addr = table + index * 8;

        pte = address_space_ldq(env_cpu(env)->as, pte_addr, MEMTXATTRS_UNSPECIFIED, &tx);
        if (tx != MEMTX_OK) {
            arc_mmu_set_fault_sts(env, debug, level);
            return ARC_MMU_TRANSLATE_MISS;
        }

        qemu_log_mask(CPU_LOG_MMU,
                      "arc: mmu: walk L%u pte_addr=0x%" HWADDR_PRIx
                      " raw=0x%" PRIx64 " index=%u\n",
                      level, pte_addr, pte, index);

        pte_type = FIELD_EX64(pte, ARC_MMU_PTE_TABLE, TYPE);

        if (pte_type == ARC_MMU_PTE_TYPE_TABLE && level < geo->last_level) {
            nxt |= pte & ARC_MMU_PTE_TABLE_NXT_MASK;
            table = arc_mmu_extract_addr(pte, geo->granule_bits, geo->pa_bits);
            continue;
        }

        /* A page PTE has the table type, but only at the last level */
        is_page = pte_type == ARC_MMU_PTE_TYPE_TABLE;
        is_block = pte_type == ARC_MMU_PTE_TYPE_BLOCK && (geo->block_levels & BIT(level));
        if (!is_page && !is_block) {
            arc_mmu_set_fault_sts(env, debug, level);
            return ARC_MMU_TRANSLATE_MISS;
        }

        if (!FIELD_EX64(pte, ARC_MMU_PTE_BLOCK, AF)) {
            arc_mmu_set_fault_sts(env, debug, level);
            return ARC_MMU_TRANSLATE_ACCESS_FLAG;
        }

        /* The leaf maps the remain low bits of the address */
        *paddr = arc_mmu_extract_addr(pte, remain, geo->pa_bits) |
                 extract64(vaddr, 0, remain);
        *prot = arc_mmu_leaf_prot(env, pte, nxt, user);

        if (!debug && !arc_mmu_access_ok(*prot, type)) {
            return ARC_MMU_TRANSLATE_PROTV;
        }

        return ARC_MMU_TRANSLATE_OK;
    }
}

ARCMMUTranslateResult arc_mmu_translate(CPUARCState *env, target_ulong vaddr,
                               MMUAccessType type, bool user, bool debug,
                               hwaddr *paddr, int *prot)
{
    ARCMMUType mmu_type;
    uint32_t t0sz;
    uint32_t t1sz;
    ARCMMURegion region;

    if (!FIELD_EX32(env->aux_mmu_ctrl, AUX_MMU_CTRL, EN)) {
        *paddr = vaddr;
        *prot = PAGE_READ | PAGE_WRITE | PAGE_EXEC;
        return ARC_MMU_TRANSLATE_OK;
    }

    mmu_type = arc_mmu_get_type(env);
    t0sz = arc_mmu_sanitize_tsz(mmu_type, FIELD_EX32(env->aux_mmu_ttbc, AUX_MMU_TTBC, T0SZ));
    t1sz = arc_mmu_sanitize_tsz(mmu_type, FIELD_EX32(env->aux_mmu_ttbc, AUX_MMU_TTBC, T1SZ));
    region = arc_mmu_get_region(vaddr, t0sz, t1sz);

    qemu_log_mask(CPU_LOG_MMU,
                  "arc: mmu: translate vaddr=0x" TARGET_FMT_lx " %s region=%s\n",
                  vaddr,
                  type == MMU_INST_FETCH ? "fetch" :
                  type == MMU_DATA_STORE ? "store" : "load",
                  region == ARC_MMU_REGION_RTP0 ? "RTP0" :
                  region == ARC_MMU_REGION_RTP1 ? "RTP1" : "hole");

    switch (region) {
    case ARC_MMU_REGION_RTP0:
        return arc_mmu_walk(env, &arc_mmu_geometry[mmu_type], t0sz, env->aux_mmu_rtp0,
                            vaddr, type, user, debug, paddr, prot);
    case ARC_MMU_REGION_RTP1:
        return arc_mmu_walk(env, &arc_mmu_geometry[mmu_type], t1sz, env->aux_mmu_rtp1,
                            vaddr, type, user, debug, paddr, prot);
    case ARC_MMU_REGION_HOLE:
        arc_mmu_set_fault_sts(env, debug, 0);
        return ARC_MMU_TRANSLATE_HOLE;
    default:
        g_assert_not_reached();
    }
}

/* The exception for each translation fault and access type */
static const ARCException arc_mmu_exceptions[][MMU_INST_FETCH + 1] = {
    [ARC_MMU_TRANSLATE_MISS] = {
        [MMU_DATA_LOAD]  = ARC_EXCP_TLB_MISS_D_LD,
        [MMU_DATA_STORE] = ARC_EXCP_TLB_MISS_D_ST,
        [MMU_INST_FETCH] = ARC_EXCP_TLB_MISS_I,
    },
    [ARC_MMU_TRANSLATE_HOLE] = {
        [MMU_DATA_LOAD]  = ARC_EXCP_TLB_MISS_D_INV_ADDR,
        [MMU_DATA_STORE] = ARC_EXCP_TLB_MISS_D_INV_ADDR,
        [MMU_INST_FETCH] = ARC_EXCP_TLB_MISS_I_INV_ADDR,
    },
    [ARC_MMU_TRANSLATE_ACCESS_FLAG] = {
        [MMU_DATA_LOAD]  = ARC_EXCP_TLB_MISS_D_ACCESS_FLAG,
        [MMU_DATA_STORE] = ARC_EXCP_TLB_MISS_D_ACCESS_FLAG,
        [MMU_INST_FETCH] = ARC_EXCP_TLB_MISS_I_ACCESS_FLAG,
    },
    [ARC_MMU_TRANSLATE_PROTV] = {
        [MMU_DATA_LOAD]  = ARC_EXCP_PROTV_LD,
        [MMU_DATA_STORE] = ARC_EXCP_PROTV_ST,
        [MMU_INST_FETCH] = ARC_EXCP_PROTV_EX,
    },
};

G_NORETURN void arc_mmu_raise(CPUARCState *env, ARCMMUTranslateResult result,
                              MMUAccessType access_type, bool rmw,
                              target_ulong address, uintptr_t retaddr)
{
    ARCException excp;
    int parameter = 0;

    g_assert(result == ARC_MMU_TRANSLATE_MISS ||
             result == ARC_MMU_TRANSLATE_HOLE ||
             result == ARC_MMU_TRANSLATE_ACCESS_FLAG ||
             result == ARC_MMU_TRANSLATE_PROTV);
    g_assert(access_type <= MMU_INST_FETCH);

    if (rmw && result == ARC_MMU_TRANSLATE_MISS) {
        excp = ARC_EXCP_TLB_MISS_D_RMW;
    } else if (rmw && result == ARC_MMU_TRANSLATE_PROTV) {
        excp = ARC_EXCP_PROTV_RMW;
    } else {
        excp = arc_mmu_exceptions[result][access_type];
    }

    if (result == ARC_MMU_TRANSLATE_PROTV) {
        parameter = ARC_EXCP_PROTV_PARAM_MMU;
    }

    qemu_log_mask(CPU_LOG_MMU,
                  "arc: mmu: fault result=%d vaddr=0x" TARGET_FMT_lx
                  " sts=0x%x\n",
                  result, address, env->aux_mmu_fault_sts);

    env->excp_mem_addr = address;
    arc_raise_exception(env, excp, parameter, retaddr);
}

static void arc_mmu_flush(CPUARCState *env)
{
    tlb_flush(env_cpu(env));
}

/* Common ARCv3 AUX registers */

target_ulong arc_aux_mmu_tlb_data0_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_tlb_data0;
}

void arc_aux_mmu_tlb_data0_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_tlb_data0 = value;
}

target_ulong arc_aux_mmu_tlb_data1_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_tlb_data1;
}

void arc_aux_mmu_tlb_data1_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_tlb_data1 = value;
}

target_ulong arc_aux_mmu_tlb_idx_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_tlb_idx;
}

void arc_aux_mmu_tlb_idx_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_tlb_idx = value;
}

void arc_aux_mmu_tlb_cmd_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    switch (FIELD_EX32(value, AUX_MMU_TLB_CMD, CMD)) {
    case ARC_MMU_TLB_CMD_READ:
        /* QEMU has no TLB entries to read */
        break;
    case ARC_MMU_TLB_CMD_INVALIDATE_ALL:
    case ARC_MMU_TLB_CMD_INVALIDATE_ASID:
    case ARC_MMU_TLB_CMD_INVALIDATE_ADDR:
    case ARC_MMU_TLB_CMD_INVALIDATE_REGION:
        arc_mmu_flush(env);
        break;
    default:
        arc_raise_exception(env, ARC_EXCP_ILLEGAL_INSTRUCTION,
                            ARC_EXCP_INST_ERROR_PARAM_TLB_CMD, retaddr);
    }

    env->aux_mmu_tlb_cmd = value;
}

target_ulong arc_aux_mmu_ctrl_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_ctrl;
}

void arc_aux_mmu_ctrl_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_ctrl = value;
    arc_mmu_flush(env);
}

target_ulong arc_aux_mmu_ttbc_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_ttbc;
}

void arc_aux_mmu_ttbc_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_ttbc = value;
    arc_mmu_flush(env);
}

target_ulong arc_aux_mmu_fault_sts_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_fault_sts;
}

#ifdef TARGET_ARCV3_64

target_ulong arc_aux_mmu_rtp0_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_rtp0;
}

void arc_aux_mmu_rtp0_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_rtp0 = value;
    arc_mmu_flush(env);
}

target_ulong arc_aux_mmu_rtp1_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_rtp1;
}

void arc_aux_mmu_rtp1_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_rtp1 = value;
    arc_mmu_flush(env);
}

target_ulong arc_aux_mmu_mem_attr_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_mem_attr;
}

void arc_aux_mmu_mem_attr_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_mem_attr = value;
}

#else

/* HS5x accesses the 64-bit RTP and MEM_ATTR registers as LO/HI halves */

target_ulong arc_aux_mmu_rtp0lo_read(CPUARCState *env, uintptr_t retaddr)
{
    return extract64(env->aux_mmu_rtp0, 0, 32);
}

void arc_aux_mmu_rtp0lo_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_rtp0 = deposit64(env->aux_mmu_rtp0, 0, 32, value);
    arc_mmu_flush(env);
}

target_ulong arc_aux_mmu_rtp0hi_read(CPUARCState *env, uintptr_t retaddr)
{
    return extract64(env->aux_mmu_rtp0, 32, 32);
}

void arc_aux_mmu_rtp0hi_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_rtp0 = deposit64(env->aux_mmu_rtp0, 32, 32, value);
    arc_mmu_flush(env);
}

target_ulong arc_aux_mmu_rtp1lo_read(CPUARCState *env, uintptr_t retaddr)
{
    return extract64(env->aux_mmu_rtp1, 0, 32);
}

void arc_aux_mmu_rtp1lo_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_rtp1 = deposit64(env->aux_mmu_rtp1, 0, 32, value);
    arc_mmu_flush(env);
}

target_ulong arc_aux_mmu_rtp1hi_read(CPUARCState *env, uintptr_t retaddr)
{
    return extract64(env->aux_mmu_rtp1, 32, 32);
}

void arc_aux_mmu_rtp1hi_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_rtp1 = deposit64(env->aux_mmu_rtp1, 32, 32, value);
    arc_mmu_flush(env);
}

target_ulong arc_aux_mmu_mem_attr_lo_read(CPUARCState *env, uintptr_t retaddr)
{
    return extract64(env->aux_mmu_mem_attr, 0, 32);
}

void arc_aux_mmu_mem_attr_lo_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_mem_attr = deposit64(env->aux_mmu_mem_attr, 0, 32, value);
}

target_ulong arc_aux_mmu_mem_attr_hi_read(CPUARCState *env, uintptr_t retaddr)
{
    return extract64(env->aux_mmu_mem_attr, 32, 32);
}

void arc_aux_mmu_mem_attr_hi_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_mem_attr = deposit64(env->aux_mmu_mem_attr, 32, 32, value);
}

#endif
