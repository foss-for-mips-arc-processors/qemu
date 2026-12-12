/*
 * A jump or a branch with a delay slot and a LIMM operand raises Illegal Instruction
 * at the branch, even if the condition is false: the LIMM would be the first
 * word of the delay slot. STATUS32.DE is not set, as the branch is not in a
 * delay slot. The target of the jumps is not mapped, to fail fast.
 *
 * GAS rejects it, so each one is written as its encoding with the delay bit set
 * (shown as the name of the branch with ".d").
 */

#include "macros_exc.inc"

    test_begin

    bl      exc_init

    /* j.d 0x1000, Z = 1 */
    branch_limm_raises 1, 0x2021, 0x0f80, 0x0000, 0x1000
    /* j.d 0x1000, Z = 0 */
    branch_limm_raises 0, 0x2021, 0x0f80, 0x0000, 0x1000
    /* jeq.d 0x1000, Z = 1 */
    branch_limm_raises 1, 0x20e1, 0x0f81, 0x0000, 0x1000
    /* jeq.d 0x1000, Z = 0 */
    branch_limm_raises 0, 0x20e1, 0x0f81, 0x0000, 0x1000
    /* jne.d 0x1000, Z = 1 */
    branch_limm_raises 1, 0x20e1, 0x0f82, 0x0000, 0x1000
    /* jne.d 0x1000, Z = 0 */
    branch_limm_raises 0, 0x20e1, 0x0f82, 0x0000, 0x1000
    /* jl.d 0x1000, Z = 1 */
    branch_limm_raises 1, 0x2023, 0x0f80, 0x0000, 0x1000
    /* jl.d 0x1000, Z = 0 */
    branch_limm_raises 0, 0x2023, 0x0f80, 0x0000, 0x1000
    /* jleq.d 0x1000, Z = 1 */
    branch_limm_raises 1, 0x20e3, 0x0f81, 0x0000, 0x1000
    /* jleq.d 0x1000, Z = 0 */
    branch_limm_raises 0, 0x20e3, 0x0f81, 0x0000, 0x1000
    /* breq.d 0x12345678,r0,1f, Z = 1 */
    branch_limm_raises 1, 0x0e11, 0x7020, 0x1234, 0x5678
    /* breq.d 0x12345678,r0,1f, Z = 0 */
    branch_limm_raises 0, 0x0e11, 0x7020, 0x1234, 0x5678
    /* brne.d 0x12345678,r0,1f, Z = 1 */
    branch_limm_raises 1, 0x0e11, 0x7021, 0x1234, 0x5678
    /* brne.d 0x12345678,r0,1f, Z = 0 */
    branch_limm_raises 0, 0x0e11, 0x7021, 0x1234, 0x5678
    /* brlt.d r0,0x12345678,1f, Z = 1 */
    branch_limm_raises 1, 0x0811, 0x0fa2, 0x1234, 0x5678
    /* brlt.d r0,0x12345678,1f, Z = 0 */
    branch_limm_raises 0, 0x0811, 0x0fa2, 0x1234, 0x5678
    /* brge.d r0,0x12345678,1f, Z = 1 */
    branch_limm_raises 1, 0x0811, 0x0fa3, 0x1234, 0x5678
    /* brge.d r0,0x12345678,1f, Z = 0 */
    branch_limm_raises 0, 0x0811, 0x0fa3, 0x1234, 0x5678
    /* bbit0.d 0x12345678,0,1f, Z = 1 */
    branch_limm_raises 1, 0x0e11, 0x7036, 0x1234, 0x5678
    /* bbit0.d 0x12345678,0,1f, Z = 0 */
    branch_limm_raises 0, 0x0e11, 0x7036, 0x1234, 0x5678
    /* bbit1.d 0x12345678,0,1f, Z = 1 */
    branch_limm_raises 1, 0x0e11, 0x7037, 0x1234, 0x5678
    /* bbit1.d 0x12345678,0,1f, Z = 0 */
    branch_limm_raises 0, 0x0e11, 0x7037, 0x1234, 0x5678
    /* bbit0.d r0,0x12345678,1f, Z = 1 */
    branch_limm_raises 1, 0x0811, 0x0fa6, 0x1234, 0x5678
    /* bbit0.d r0,0x12345678,1f, Z = 0 */
    branch_limm_raises 0, 0x0811, 0x0fa6, 0x1234, 0x5678
    /* bbit1.d r0,0x12345678,1f, Z = 1 */
    branch_limm_raises 1, 0x0811, 0x0fa7, 0x1234, 0x5678
    /* bbit1.d r0,0x12345678,1f, Z = 0 */
    branch_limm_raises 0, 0x0811, 0x0fa7, 0x1234, 0x5678

    test_end
