/*
 * The delay slot of a branch that is not taken is an ordinary instruction:
 * STATUS32.DE is not set. A jump, a branch or an instruction with LIMM there
 * executes and does not raise an exception, as on nSIM. The branches are not
 * taken because Z is 1, the "9:" target of them fails, and the delay slot is
 * written as its encoding because GAS rejects it.
 */

#include "macros_exc.inc"

    test_begin

    bl      exc_init

    /* An instruction with LIMM: the size of the delay slot is 8 bytes */
    exc_reset 2f
    mov     r2, 0
    cmp     r0, r0
    .align  4
    bne.d   9f
    /* add r2,r2,0x12345 */
    .short  0x2200, 0x0f82, 0x0001, 0x2345
    nop
    b       2f
9:
    b       fail
2:
    exc_check_none
    check   r2, 0x12345

    /* A branch jumps over "b fail" to 2: */
    exc_reset 2f
    cmp     r0, r0
    .align  4
    bne.d   9f
    /* b 2f */
    .short  0x000d, 0x0000
    nop
9:
    b       fail
2:
    exc_check_none

    /* A jump with a true condition: r1 = 2f */
    exc_reset 2f
    mov     r1, 2f
    cmp     r0, r0
    .align  4
    bne.d   9f
    /* jeq [r1] */
    .short  0x20e0, 0x0041
    nop
9:
    b       fail
2:
    exc_check_none

    test_end
