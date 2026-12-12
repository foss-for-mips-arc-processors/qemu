/*
 * Control flow instructions in the delay slot of a taken branch raise Illegal
 * Instruction Sequence in the delay slot: a jump or a branch, a loop, RTIE, JLI_S,
 * BI, BIH, ENTER_S and LEAVE_S (with operands). The exception is raised before
 * the instruction does anything, STATUS32.DE is saved in ERSTATUS and ERET is the
 * address of the delay slot. The conditional ones raise it with a true and with a
 * false condition, Z is 1 here.
 *
 * GAS rejects them in a delay slot, so each one is written as its encoding.
 */

#include "macros_exc.inc"

    test_begin

    bl      exc_init

    /* b 1f */
    delay_slot_raises "b.d 9f", 0x000d, 0x0000
    /* beq 1f */
    delay_slot_raises "b.d 9f", 0x000c, 0x0001
    /* bne 1f */
    delay_slot_raises "b.d 9f", 0x000c, 0x0002
    /* bl 1f */
    delay_slot_raises "b.d 9f", 0x080e, 0x0000
    /* b_s 1f */
    delay_slot_raises "b.d 9f", 0xf006
    /* beq_s 1f */
    delay_slot_raises "b.d 9f", 0xf206
    /* bne_s 1f */
    delay_slot_raises "b.d 9f", 0xf406
    /* bl_s 1f */
    delay_slot_raises "b.d 9f", 0xf803
    /* j [r1] */
    delay_slot_raises "b.d 9f", 0x2020, 0x0040
    /* jeq [r1] */
    delay_slot_raises "b.d 9f", 0x20e0, 0x0041
    /* jne [r1] */
    delay_slot_raises "b.d 9f", 0x20e0, 0x0042
    /* jl [r1] */
    delay_slot_raises "b.d 9f", 0x2022, 0x0040
    /* j_s [r1] */
    delay_slot_raises "b.d 9f", 0x7900
    /* j_s [blink] */
    delay_slot_raises "b.d 9f", 0x7ee0
    /* jeq_s [blink] */
    delay_slot_raises "b.d 9f", 0x7ce0
    /* jne_s [blink] */
    delay_slot_raises "b.d 9f", 0x7de0
    /* jl_s [r1] */
    delay_slot_raises "b.d 9f", 0x7940
    /* jli_s 0 */
    delay_slot_raises "b.d 9f", 0x5800
    /* bi [r1] */
    delay_slot_raises "b.d 9f", 0x2024, 0x0040
    /* bih [r1] */
    delay_slot_raises "b.d 9f", 0x2025, 0x0040
    /* breq r0,r0,1f */
    delay_slot_raises "b.d 9f", 0x080d, 0x0000
    /* brne r0,r0,1f */
    delay_slot_raises "b.d 9f", 0x080d, 0x0001
    /* breq_s r0,0,1f */
    delay_slot_raises "b.d 9f", 0xe806
    /* brne_s r0,0,1f */
    delay_slot_raises "b.d 9f", 0xe886
    /* bbit0 r0,0,1f */
    delay_slot_raises "b.d 9f", 0x080d, 0x0016
    /* bbit1 r0,0,1f */
    delay_slot_raises "b.d 9f", 0x080d, 0x0017
    /* dbnz r3,1f */
    delay_slot_raises "b.d 9f", 0x238c, 0x0180
    /* lp 1f */
    delay_slot_raises "b.d 9f", 0x20a8, 0x0180
    /* lpeq 1f */
    delay_slot_raises "b.d 9f", 0x20e8, 0x01a1
    /* lpne 1f */
    delay_slot_raises "b.d 9f", 0x20e8, 0x01a2
    /* rtie */
    delay_slot_raises "b.d 9f", 0x246f, 0x003f
    /* enter_s {r13} */
    delay_slot_raises "b.d 9f", 0xc0e2
    /* enter_s {fp} */
    delay_slot_raises "b.d 9f", 0xc1e0
    /* enter_s {blink} */
    delay_slot_raises "b.d 9f", 0xc2e0
    /* leave_s {r13} */
    delay_slot_raises "b.d 9f", 0xc0c2
    /* leave_s {fp} */
    delay_slot_raises "b.d 9f", 0xc1c0
    /* leave_s {blink} */
    delay_slot_raises "b.d 9f", 0xc2c0
    /* leave_s {pcl} */
    delay_slot_raises "b.d 9f", 0xc4c0

    test_end
