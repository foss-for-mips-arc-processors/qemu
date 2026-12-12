/*
 * These instructions in the delay slot of a taken branch are fine: no exception
 * and they are executed. ENTER_S and LEAVE_S without registers, an instruction
 * that has LIMM only as the destination (it is not a source operand, and there
 * is no LIMM word), a 16-bit instruction and an instruction with a false
 * predicate.
 */

#include "macros_exc.inc"

    test_begin

    bl      exc_init
    exc_reset 9f

    /* enter_s 0 and leave_s 0 */
    .align  4
    b.d     9f
    /* enter_s 0, GAS rejects it as a jump */
    .short  0xc0e0
    nop
    b       fail
9:
    .align  4
    b.d     9f
    /* leave_s 0 */
    .short  0xc0c0
    nop
    b       fail
9:

    /* add 0,r2,r2: LIMM as the destination */
    mov     r2, 7
    .align  4
    b.d     9f
    add     0, r2, r2
    b       fail
9:
    check   r2, 7

    /* add_s r2,r2,1: executed in the delay slot */
    .align  4
    b.d     9f
    add_s   r2, r2, 1
    b       fail
9:
    check   r2, 8

    /* mov.ne r2,3: the predicate is false, r2 is not changed */
    cmp     r0, r0
    .align  4
    b.d     9f
    mov.ne  r2, 3
    b       fail
9:
    check   r2, 8

    exc_check_none

    test_end
