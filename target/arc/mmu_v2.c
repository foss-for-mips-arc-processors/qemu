#include "qemu/osdep.h"
#include "qemu/log.h"
#include "cpu.h"
#include "mmu.h"
#include "exec/cputlb.h"
#include "exec/cpu-common.h"
#include "exec/page-protection.h"
#include "exec/target_page.h"

/* TODO: Implement super pages */
/* TODO: Implement Shared ASID */
/* TODO: Implement different MMU modes */
/* TODO: Implement TLBProbe command */
/* TODO: Implement TLBGetIndex command */

/*
 * Helpers operating on packed page descriptors and the TLB array.
 */

/* Virtual page number of an address (page offset and bit 31 cleared) */
static inline uint32_t arc_mmu_vpn(uint32_t addr)
{
    return addr & ARC_MMU_VPN_MASK;
}

/*
 * Index of the first way of the TLB set serving the given VPN. The ways of
 * a set have consecutive indexes, the same as TLBIndex uses.
 */
static inline uint32_t arc_mmu_get_first_index_of_set(uint32_t vpn)
{
    uint32_t set = (vpn >> ARC_MMU_PAGE_BITS) & (ARC_MMU_TLB_SETS - 1);

    return set * ARC_MMU_TLB_WAYS;
}

static bool arc_mmu_entry_matches(uint32_t pd0, uint32_t vpn, uint32_t asid)
{
    if (!(pd0 & R_AUX_MMU_TLBPD0_V_MASK)) {
        return false;
    }

    if (arc_mmu_vpn(pd0) != vpn) {
        return false;
    }

    if (pd0 & R_AUX_MMU_TLBPD0_G_MASK) {
        return true;
    }

    return FIELD_EX32(pd0, AUX_MMU_TLBPD0, A) == asid;
}

/* QEMU page protection flags granted by the entry's permission bits */
static int arc_mmu_page_prot(uint32_t pd1, bool user)
{
    int prot = 0;

    if (pd1 & (user ? R_AUX_MMU_TLBPD1_RU_MASK : R_AUX_MMU_TLBPD1_RK_MASK)) {
        prot |= PAGE_READ;
    }

    if (pd1 & (user ? R_AUX_MMU_TLBPD1_WU_MASK : R_AUX_MMU_TLBPD1_WK_MASK)) {
        prot |= PAGE_WRITE;
    }

    if (pd1 & (user ? R_AUX_MMU_TLBPD1_EU_MASK : R_AUX_MMU_TLBPD1_EK_MASK)) {
        prot |= PAGE_EXEC;
    }

    return prot;
}

/*
 * Translate a virtual address to a physical address. Side-effect free: the
 * caller decides whether to update TLBPD0 and raise an exception.
 */
ARCMMUTranslateResult arc_mmu_translate(CPUARCState *env, target_ulong vaddr,
                               MMUAccessType type, bool user, bool debug,
                               hwaddr *paddr, int *prot)
{
    arc_mmu_tlb_entry_t *hit = NULL;
    uint32_t vpn, first;
    int matches = 0;
    int page_prot;

    /* When the MMU is disabled every address is mapped directly */
    if (!env->aux_mmu_pid.enabled) {
        *paddr = vaddr;
        *prot = PAGE_READ | PAGE_WRITE | PAGE_EXEC;
        return ARC_MMU_TRANSLATE_OK;
    }

    /* The upper 2 GB are not translated and reserved for the kernel */
    if (vaddr >= ARC_MMU_TRANSLATED_END) {
        /* Upper 2 GB are not available in user mode when MMU is enabled */
        if (user && !debug) {
            return ARC_MMU_TRANSLATE_PROTV;
        }

        *paddr = vaddr;
        *prot = PAGE_READ | PAGE_WRITE | PAGE_EXEC;
        return ARC_MMU_TRANSLATE_OK;
    }

    vpn = arc_mmu_vpn(vaddr);
    first = arc_mmu_get_first_index_of_set(vpn);

    for (uint32_t i = first; i < first + ARC_MMU_TLB_WAYS; i++) {
        if (arc_mmu_entry_matches(env->mmu_tlb[i].pd0, vpn, env->aux_mmu_pid.asid)) {
            hit = &env->mmu_tlb[i];
            matches++;
        }
    }

    /* It's OS's responsibility to provide missing pages */
    if (matches == 0) {
        return ARC_MMU_TRANSLATE_MISS;
    }

    /* It's OS's responsibility to fix overlapping pages */
    if (matches > 1) {
        return ARC_MMU_TRANSLATE_OVERLAP;
    }

    page_prot = arc_mmu_page_prot(hit->pd1, user);

    /* PAGE_READ, PAGE_WRITE and PAGE_EXEC are 1 << MMUAccessType */
    if (!debug && !(page_prot & (1 << type))) {
        return ARC_MMU_TRANSLATE_PROTV;
    }

    *paddr = (hit->pd1 & ARC_MMU_PAGE_MASK) | (vaddr & ~ARC_MMU_PAGE_MASK);
    *prot = page_prot;
    return ARC_MMU_TRANSLATE_OK;
}

/* Names of access types for logging, indexed by MMUAccessType */
static const char * const arc_mmu_access_names[] = {
    [MMU_DATA_LOAD]  = "load",
    [MMU_DATA_STORE] = "store",
    [MMU_INST_FETCH] = "fetch",
};

/* Exceptions for a TLB miss, indexed by MMUAccessType */
static const ARCException arc_mmu_miss_exceptions[] = {
    [MMU_DATA_LOAD]  = ARC_EXCP_TLB_MISS_D_LD,
    [MMU_DATA_STORE] = ARC_EXCP_TLB_MISS_D_ST,
    [MMU_INST_FETCH] = ARC_EXCP_TLB_MISS_I,
};

/* Exceptions for a protection violation, indexed by MMUAccessType */
static const ARCException arc_mmu_protv_exceptions[] = {
    [MMU_DATA_LOAD]  = ARC_EXCP_PROTV_LD,
    [MMU_DATA_STORE] = ARC_EXCP_PROTV_ST,
    [MMU_INST_FETCH] = ARC_EXCP_PROTV_EX,
};

G_NORETURN void arc_mmu_raise(CPUARCState *env, ARCMMUTranslateResult result,
                              MMUAccessType access_type, bool rmw,
                              target_ulong address, uintptr_t retaddr)
{
    ARCException excp;
    int parameter = 0;
    const char *reason;

    switch (result) {
    case ARC_MMU_TRANSLATE_MISS:
        reason = "TLB miss";
        excp = rmw ? ARC_EXCP_TLB_MISS_D_RMW : arc_mmu_miss_exceptions[access_type];

        /*
         * Load TLBPD0 with the faulting VPN and the current ASID and set the
         * valid bit (the global bit stays clear) to aid the TLB miss handler.
         */
        env->aux_mmu_tlbpd0 = FIELD_DP32(arc_mmu_vpn(address) | R_AUX_MMU_TLBPD0_V_MASK,
                                         AUX_MMU_TLBPD0, A, env->aux_mmu_pid.asid);
        break;

    case ARC_MMU_TRANSLATE_PROTV:
        reason = "protection violation";
        excp = rmw ? ARC_EXCP_PROTV_RMW : arc_mmu_protv_exceptions[access_type];
        parameter = ARC_EXCP_PROTV_PARAM_MMU;
        break;

    case ARC_MMU_TRANSLATE_OVERLAP:
        reason = "TLB overlap (machine check)";
        excp = ARC_EXCP_TLB_OVERLAP;
        break;

    default:
        g_assert_not_reached();
    }

    qemu_log_mask(CPU_LOG_MMU,
                  "arc: mmu: %s: vaddr=0x%08x %s %s asid=0x%02x at pc=0x%08x\n",
                  reason, (uint32_t)address, arc_mmu_access_names[access_type],
                  arc_in_user_mode(env) ? "user" : "kernel",
                  env->aux_mmu_pid.asid, env->pc);

    env->excp_mem_addr = address;
    arc_raise_exception(env, excp, parameter, retaddr);
}

/*
 * TLB maintenance commands.
 *
 * mmu_tlb is the JTLB, and QEMU's own TLB plays the role of the uTLBs
 * (micro TLBs). Like the uTLBs, it may keep a translation after the JTLB
 * entry changes, until a command invalidates the uTLBs:
 *   - TLBWrite and IVUTLB invalidate all uTLB entries;
 *   - TLBInsert and TLBDelete invalidate uTLB entries of their page;
 *   - TLBWriteNI and TLBRead do not touch the uTLBs.
 * TLBInsert also invalidates the uTLB entries of a JTLB entry it evicts.
 * The hardware may keep them (nSIM does), but dropping them is always safe.
 */

/* Invalidate the uTLB entries of an ARC page, which spans two QEMU pages */
static void arc_mmu_flush_page(CPUARCState *env, uint32_t vpn)
{
    for (uint32_t addr = vpn; addr < vpn + ARC_MMU_PAGE_SIZE; addr += TARGET_PAGE_SIZE) {
        tlb_flush_page(env_cpu(env), addr);
    }
}

/* Report the outcome of a TLB command through TLBIndex */
static void arc_mmu_tlbindex_result(CPUARCState *env, uint32_t index,
                                    bool error, uint32_t rc)
{
    env->aux_mmu_tlbindex.index = index;
    env->aux_mmu_tlbindex.rc = rc;
    env->aux_mmu_tlbindex.error = error;
}

/*
 * The entry selected by TLBIndex, for TLBWrite and TLBRead. If the index is
 * out of range, set the error flag in TLBIndex and return NULL.
 */
static arc_mmu_tlb_entry_t *arc_mmu_indexed_entry(CPUARCState *env)
{
    uint32_t index = env->aux_mmu_tlbindex.index;

    if (index >= ARC_MMU_TLB_ENTRIES) {
        qemu_log_mask(CPU_LOG_MMU,
                      "arc: mmu: TLBIndex=%u is out of range\n", index);
        arc_mmu_tlbindex_result(env, 0, true, ARC_MMU_TLBINDEX_RC_NORMAL);
        return NULL;
    }

    return &env->mmu_tlb[index];
}

/* Write the staged TLBPD0/TLBPD1 to the entry selected by TLBIndex */
static void arc_mmu_cmd_write(CPUARCState *env)
{
    arc_mmu_tlb_entry_t *entry = arc_mmu_indexed_entry(env);

    if (entry == NULL) {
        return;
    }

    entry->pd0 = env->aux_mmu_tlbpd0;
    entry->pd1 = env->aux_mmu_tlbpd1;

    qemu_log_mask(CPU_LOG_MMU,
                  "arc: mmu: TLBWrite: index=%u pd0=0x%08x pd1=0x%08x\n",
                  env->aux_mmu_tlbindex.index, entry->pd0, entry->pd1);
}

/* Read the entry selected by TLBIndex into TLBPD0/TLBPD1 */
static void arc_mmu_cmd_read(CPUARCState *env)
{
    arc_mmu_tlb_entry_t *entry = arc_mmu_indexed_entry(env);

    /* An index out of range reads an entry with all bits cleared */
    if (entry == NULL) {
        env->aux_mmu_tlbpd0 = 0;
        env->aux_mmu_tlbpd1 = 0;
        return;
    }

    env->aux_mmu_tlbpd0 = entry->pd0;
    env->aux_mmu_tlbpd1 = entry->pd1;

    qemu_log_mask(CPU_LOG_MMU,
                  "arc: mmu: TLBRead: index=%u pd0=0x%08x pd1=0x%08x\n",
                  env->aux_mmu_tlbindex.index, entry->pd0, entry->pd1);

    /* A successful read clears the error flag and result code */
    arc_mmu_tlbindex_result(env, env->aux_mmu_tlbindex.index, false,
                            ARC_MMU_TLBINDEX_RC_NORMAL);
}

/*
 * Invalidate every JTLB entry matched by the given TLBPD0, and the uTLB
 * entries of the page. A global TLBPD0 matches every entry of its page,
 * whatever its ASID. A non-global TLBPD0 matches the entries a lookup with
 * its ASID would use. Return the number of deleted JTLB entries and save
 * the index of the last one in env->mmu_last_deleted_index.
 */
static int arc_mmu_delete_matches(CPUARCState *env, uint32_t pd0)
{
    uint32_t vpn = arc_mmu_vpn(pd0);
    uint32_t asid = FIELD_EX32(pd0, AUX_MMU_TLBPD0, A);
    bool global = pd0 & R_AUX_MMU_TLBPD0_G_MASK;
    uint32_t first = arc_mmu_get_first_index_of_set(vpn);
    int deleted = 0;

    /* An invalid TLBPD0 does not match any entry */
    if (!(pd0 & R_AUX_MMU_TLBPD0_V_MASK)) {
        return 0;
    }

    /* The uTLB entries are deleted even if the page is not in the JTLB */
    arc_mmu_flush_page(env, vpn);

    for (uint32_t i = first; i < first + ARC_MMU_TLB_WAYS; i++) {
        uint32_t pd0_stored = env->mmu_tlb[i].pd0;
        bool matches;

        if (global) {
            matches = (pd0_stored & R_AUX_MMU_TLBPD0_V_MASK) && arc_mmu_vpn(pd0_stored) == vpn;
        } else {
            matches = arc_mmu_entry_matches(pd0_stored, vpn, asid);
        }

        if (matches) {
            env->mmu_tlb[i].pd0 &= ~R_AUX_MMU_TLBPD0_V_MASK;
            env->mmu_last_deleted_index = i;
            deleted++;
        }
    }

    return deleted;
}

/* Insert the staged entry, after deleting all entries matching its VPN */
static void arc_mmu_cmd_insert(CPUARCState *env)
{
    uint32_t pd0 = env->aux_mmu_tlbpd0;
    uint32_t first = arc_mmu_get_first_index_of_set(arc_mmu_vpn(pd0));
    uint32_t i;
    int deleted;

    /* An invalid TLBPD0 is not inserted and nothing is deleted */
    if (!(pd0 & R_AUX_MMU_TLBPD0_V_MASK)) {
        arc_mmu_tlbindex_result(env, 0, true, ARC_MMU_TLBINDEX_RC_NORMAL);
        return;
    }

    deleted = arc_mmu_delete_matches(env, pd0);

    /* Take the first free way of the set, or a round-robin victim */
    for (i = first; i < first + ARC_MMU_TLB_WAYS; i++) {
        if (!(env->mmu_tlb[i].pd0 & R_AUX_MMU_TLBPD0_V_MASK)) {
            break;
        }
    }

    if (i == first + ARC_MMU_TLB_WAYS) {
        i = first + env->mmu_victim++ % ARC_MMU_TLB_WAYS;

        /* Also drop the evicted entry from the uTLBs */
        arc_mmu_flush_page(env, arc_mmu_vpn(env->mmu_tlb[i].pd0));
    }

    env->mmu_tlb[i].pd0 = pd0;
    env->mmu_tlb[i].pd1 = env->aux_mmu_tlbpd1;

    qemu_log_mask(CPU_LOG_MMU,
                  "arc: mmu: TLBInsert: vpn=0x%08x asid=0x%02x%s pd1=0x%08x -> index=%u (replaced %d)\n",
                  arc_mmu_vpn(pd0), FIELD_EX32(pd0, AUX_MMU_TLBPD0, A),
                  (pd0 & R_AUX_MMU_TLBPD0_G_MASK) ? " global" : "",
                  env->aux_mmu_tlbpd1, i, deleted);

    /*
     * The error flag is set unless exactly one entry was replaced, and RC
     * tells that several entries matched. The index is the new entry, as in
     * nSIM (the PRM says 0 when several entries matched).
     */
    arc_mmu_tlbindex_result(env, i, deleted != 1,
                            deleted > 1 ? ARC_MMU_TLBINDEX_RC_MULTIPLE
                                        : ARC_MMU_TLBINDEX_RC_NORMAL);
}

/* Invalidate every entry matching the VPN/ASID staged in TLBPD0 */
static void arc_mmu_cmd_delete(CPUARCState *env)
{
    uint32_t pd0 = env->aux_mmu_tlbpd0;
    int deleted = arc_mmu_delete_matches(env, pd0);

    qemu_log_mask(CPU_LOG_MMU,
                  "arc: mmu: TLBDelete: vpn=0x%08x asid=0x%02x%s -> deleted %d\n",
                  arc_mmu_vpn(pd0), FIELD_EX32(pd0, AUX_MMU_TLBPD0, A),
                  (pd0 & R_AUX_MMU_TLBPD0_G_MASK) ? " global" : "", deleted);

    if (deleted == 1) {
        arc_mmu_tlbindex_result(env, env->mmu_last_deleted_index, false,
                                ARC_MMU_TLBINDEX_RC_NORMAL);
    } else {
        /* No match or several matches: the error flag is set, the index is 0 */
        arc_mmu_tlbindex_result(env, 0, true,
                                deleted > 1 ? ARC_MMU_TLBINDEX_RC_MULTIPLE
                                            : ARC_MMU_TLBINDEX_RC_NORMAL);
    }
}

/*
 * AUX register accessors.
 */

target_ulong arc_aux_pid_read(CPUARCState *env, uintptr_t retaddr)
{
    return arc_pack_aux_mmu_pid(&env->aux_mmu_pid);
}

void arc_aux_pid_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_unpack_aux_mmu_pid(&env->aux_mmu_pid, value);

    qemu_log_mask(CPU_LOG_MMU,
                  "arc: mmu: PID write: enabled=%d asid=0x%02x at pc=0x%08x\n",
                  env->aux_mmu_pid.enabled, env->aux_mmu_pid.asid, env->pc);

    /*
     * Unlike the uTLBs, QEMU's TLB is not tagged with the ASID, and it does
     * not depend on PID.T. Drop it when the PID changes.
     */
    tlb_flush(env_cpu(env));
}

target_ulong arc_aux_tlbindex_read(CPUARCState *env, uintptr_t retaddr)
{
    return arc_pack_aux_mmu_tlbindex(&env->aux_mmu_tlbindex);
}

void arc_aux_tlbindex_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    /* Only the INDEX field is writable; the E and RC fields are read-only */
    env->aux_mmu_tlbindex.index = FIELD_EX32(value, AUX_MMU_TLBINDEX, INDEX);
}

void arc_aux_tlbcommand_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    uint32_t cmd = FIELD_EX32(value, AUX_MMU_TLBCOMMAND, CMD);

    switch (cmd) {
    case ARC_MMU_TLB_CMD_WRITE:
        arc_mmu_cmd_write(env);
        tlb_flush(env_cpu(env));
        break;
    case ARC_MMU_TLB_CMD_WRITENI:
        arc_mmu_cmd_write(env);
        break;
    case ARC_MMU_TLB_CMD_READ:
        arc_mmu_cmd_read(env);
        break;
    case ARC_MMU_TLB_CMD_INSERT:
        arc_mmu_cmd_insert(env);
        break;
    case ARC_MMU_TLB_CMD_DELETE:
        arc_mmu_cmd_delete(env);
        break;
    case ARC_MMU_TLB_CMD_IVUTLB:
        tlb_flush(env_cpu(env));
        break;
    default:
        qemu_log_mask(LOG_UNIMP,
                      "arc: mmu: unsupported TLB command 0x%x at pc=0x%08x\n",
                      cmd, env->pc);
        break;
    }
}

target_ulong arc_aux_tlbpd0_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_tlbpd0;
}

void arc_aux_tlbpd0_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_tlbpd0 = value;
}

target_ulong arc_aux_tlbpd1_read(CPUARCState *env, uintptr_t retaddr)
{
    return env->aux_mmu_tlbpd1;
}

void arc_aux_tlbpd1_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    env->aux_mmu_tlbpd1 = value;
}

target_ulong arc_aux_scratch_data0_read(CPUARCState *env, uintptr_t retaddr) {
    return env->aux_mmu_scratch_data0;
}

void arc_aux_scratch_data0_write(CPUARCState *env, target_ulong value, uintptr_t retaddr) {
    env->aux_mmu_scratch_data0 = value;
}
