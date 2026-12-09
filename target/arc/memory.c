#include "qemu/osdep.h"
#include "cpu.h"
#include "mmu.h"
#ifdef TARGET_ARCV2
#include "mpu.h"
#endif
#include "exec/cputlb.h"
#include "exec/target_page.h"
#include "tcg/insn-start-words.h"

/*
 * Whether a data access comes from EX or EXL, which mark themselves with
 * ARC_INSN_START_RMW. Fault on RWM will require raising a distinct exception:
 * ARC_EXCP_TLB_MISS_D_RMW or ARC_EXCP_PROTV_RMW.
 */
bool arc_access_is_rmw(CPUState *cs, MMUAccessType access_type, uintptr_t retaddr)
{
    uint64_t data[INSN_START_WORDS];

    /*
     * Accesses that do not come from translated code (retaddr is 0), like the stack
     * pushes of an interrupt entry, have no instruction to check.
     */
    if (access_type == MMU_INST_FETCH || retaddr == 0) {
        return false;
    }

    if (!cpu_unwind_state_data(cs, retaddr, data)) {
        return false;
    }

    return data[1] & ARC_INSN_START_RMW;
}

/*
 * Translate an address with the MMU or check it with the MPU when one of them
 * is enabled. Without them, a virtual address is used as the physical one.
 * A core has either an MMU or an MPU, using both at the same time is not
 * implemented.
 */
bool arc_tlb_fill(CPUState *cs, vaddr address, int size,
                  MMUAccessType access_type, int mmu_idx,
                  bool probe, uintptr_t retaddr)
{
    CPUARCState *env = cpu_env(cs);
    bool user = (mmu_idx == MMU_USER_IDX);
    hwaddr paddr;
    int prot;
    ARCMMUTranslateResult result;
    bool is_rmw;

#ifdef TARGET_ARCV2
    if (arc_mpu_is_enabled(env)) {
        g_assert(!arc_mmu_is_enabled(env));
        return arc_mpu_tlb_fill(cs, address, access_type, mmu_idx, probe, retaddr);
    }
#endif

    if (!arc_mmu_is_enabled(env)) {
        paddr = (target_ulong)address;
        tlb_set_page(cs, address & TARGET_PAGE_MASK, paddr & TARGET_PAGE_MASK,
                     PAGE_READ | PAGE_WRITE | PAGE_EXEC, mmu_idx, TARGET_PAGE_SIZE);
        return true;
    }

    result = arc_mmu_translate(env, address, access_type, user, false,
                               &paddr, &prot);
    if (result == ARC_MMU_TRANSLATE_OK) {
        tlb_set_page(cs, address & TARGET_PAGE_MASK, paddr & TARGET_PAGE_MASK,
                     prot, mmu_idx, TARGET_PAGE_SIZE);
        return true;
    }

    if (probe) {
        return false;
    }

    is_rmw = arc_access_is_rmw(cs, access_type, retaddr);

    arc_mmu_raise(env, result, access_type, is_rmw, address, retaddr);
}

hwaddr arc_cpu_get_phys_page_debug(CPUState *cs, vaddr addr)
{
    CPUARCState *env = cpu_env(cs);
    hwaddr paddr;
    int prot;

    /*
     * Keep only the bits of a guest address, as arc_mmu_translate() does:
     * the monitor passes 0x80000000 as 0xffffffff80000000.
     */
    if (!arc_mmu_is_enabled(env)) {
        return (target_ulong)addr;
    }

    if (arc_mmu_translate(env, addr, MMU_DATA_LOAD, false, true, &paddr, &prot)
        == ARC_MMU_TRANSLATE_OK) {
        return paddr;
    }

    return -1;
}
