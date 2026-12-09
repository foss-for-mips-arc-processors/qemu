#ifndef ARC_CPU_MPU_H
#define ARC_CPU_MPU_H

#include "cpu.h"

bool arc_mpu_is_valid_version(uint32_t version);
bool arc_mpu_is_valid_region_count(uint32_t num_regions);
bool arc_mpu_is_enabled(CPUARCState *env);
void arc_mpu_reset(CPUARCState *env);

target_ulong arc_mpu_build_read(CPUARCState *env, uintptr_t retaddr);
target_ulong arc_mpu_en_read(CPUARCState *env, uintptr_t retaddr);
void arc_mpu_en_write(CPUARCState *env, target_ulong value, uintptr_t retaddr);
target_ulong arc_mpu_ecr_read(CPUARCState *env, uintptr_t retaddr);
target_ulong arc_mpu_rdb_read(CPUARCState *env, uint32_t region, uintptr_t retaddr);
void arc_mpu_rdb_write(CPUARCState *env, uint32_t region, target_ulong value,
                       uintptr_t retaddr);
target_ulong arc_mpu_rdp_read(CPUARCState *env, uint32_t region, uintptr_t retaddr);
void arc_mpu_rdp_write(CPUARCState *env, uint32_t region, target_ulong value,
                       uintptr_t retaddr);

bool arc_mpu_tlb_fill(CPUState *cs, vaddr address, MMUAccessType access_type,
                      int mmu_idx, bool probe, uintptr_t retaddr);

#endif
