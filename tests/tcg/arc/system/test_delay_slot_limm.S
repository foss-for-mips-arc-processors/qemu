/*
 * An instruction with a LIMM source operand in the delay slot of a taken branch
 * raises Illegal Instruction Sequence in the delay slot, and the other exception
 * it may cause (an undefined AUX register of LR, for example) is not raised. A
 * false predicate does not matter (Z is 1 here). "bl.d" and "jl.d" are checked too,
 * as their link depends on the size of the delay slot.
 *
 * GAS rejects them in a delay slot, so each one is written as its encoding.
 */

#include "macros_exc.inc"

    test_begin

    bl      exc_init

    /* add r2,r2,0x12345 */
    delay_slot_raises "b.d 9f", 0x2200, 0x0f82, 0x0001, 0x2345
    /* add r2,0x12345,r2 */
    delay_slot_raises "b.d 9f", 0x2600, 0x7082, 0x0001, 0x2345
    /* mov r2,0x12345678 */
    delay_slot_raises "b.d 9f", 0x220a, 0x0f80, 0x1234, 0x5678
    /* mov_s r2,0x12345678 */
    delay_slot_raises "b.d 9f", 0x42c3, 0x1234, 0x5678
    /* cmp_s r2,0x12345678 */
    delay_slot_raises "b.d 9f", 0x72d3, 0x1234, 0x5678
    /* add_s r2,r2,0x12345678 */
    delay_slot_raises "b.d 9f", 0x72c3, 0x1234, 0x5678
    /* st 0x12345,[r3] */
    delay_slot_raises "b.d 9f", 0x1b00, 0x0f80, 0x0001, 0x2345
    /* ld r2,[0x12345] */
    delay_slot_raises "b.d 9f", 0x1600, 0x7002, 0x0001, 0x2345
    /* sr 0x12345,[0x400] */
    delay_slot_raises "b.d 9f", 0x26ab, 0x7010, 0x0001, 0x2345
    /* lr r2,[0x12345] */
    delay_slot_raises "b.d 9f", 0x222a, 0x0f80, 0x0001, 0x2345
    /* sub.eq r2,r2,0x12345 */
    delay_slot_raises "b.d 9f", 0x22c2, 0x0f81, 0x0001, 0x2345
    /* sub.ne r2,r2,0x12345 */
    delay_slot_raises "b.d 9f", 0x22c2, 0x0f82, 0x0001, 0x2345
    /* bl.d 9f: add r2,r2,0x12345 */
    delay_slot_raises "bl.d 9f", 0x2200, 0x0f82, 0x0001, 0x2345
    /* jl.d [r1]: add r2,r2,0x12345 */
    delay_slot_raises "jl.d [r1]", 0x2200, 0x0f82, 0x0001, 0x2345
    /* beq.d 9f: add r2,r2,0x12345 */
    delay_slot_raises "beq.d 9f", 0x2200, 0x0f82, 0x0001, 0x2345

    test_end
