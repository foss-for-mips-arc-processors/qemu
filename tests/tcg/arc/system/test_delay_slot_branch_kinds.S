/*
 * A branch in the delay slot of any taken branch with a delay slot raises Illegal
 * Instruction Sequence, for example "bl.d" and "jl.d": its link (BLINK) is not
 * defined. The delay slot of each one here is "b".
 */

#include "macros_exc.inc"

    test_begin

    bl      exc_init

    /* b.d 9f */
    delay_slot_raises "b.d 9f", 0x0009, 0x0000
    /* beq.d 9f */
    delay_slot_raises "beq.d 9f", 0x0009, 0x0000
    /* bl.d 9f */
    delay_slot_raises "bl.d 9f", 0x0009, 0x0000
    /* bleq.d 9f */
    delay_slot_raises "bleq.d 9f", 0x0009, 0x0000
    /* j.d [r1] */
    delay_slot_raises "j.d [r1]", 0x0009, 0x0000
    /* jeq.d [r1] */
    delay_slot_raises "jeq.d [r1]", 0x0009, 0x0000
    /* jl.d [r1] */
    delay_slot_raises "jl.d [r1]", 0x0009, 0x0000
    /* jleq.d [r1] */
    delay_slot_raises "jleq.d [r1]", 0x0009, 0x0000
    /* j_s.d [r1] */
    delay_slot_raises "j_s.d [r1]", 0x0009, 0x0000
    /* j_s.d [blink] */
    delay_slot_raises "j_s.d [blink]", 0x0009, 0x0000
    /* jl_s.d [r1] */
    delay_slot_raises "jl_s.d [r1]", 0x0009, 0x0000
    /* breq.d r0,r0,9f */
    delay_slot_raises "breq.d r0,r0,9f", 0x0009, 0x0000
    /* bbit0.d r0,0,9f */
    delay_slot_raises "bbit0.d r0,0,9f", 0x0009, 0x0000
    /* dbnz.d r3,9f */
    delay_slot_raises "dbnz.d r3,9f", 0x0009, 0x0000

    test_end
