/*
 * Zero overhead loop: LP_END is written by SR in the body. The loop is a
 * function that runs three times with the same addresses and a different
 * LP_END written by SR (r4), so translated code must not keep the old one.
 *
 *   r4 = loop_far:  the loop end moves after "add r2", it is in the loop
 *   r4 = loop_near: the loop end stays, "add r2" runs once after the loop
 */

#include "macros.inc"

    test_begin

    mov     r4, loop_far
    bl      run_loop
    check   r0, 3
    check   r1, 3
    check   r2, 3
    check   lp_count, 0

    mov     r4, loop_near
    bl      run_loop
    check   r0, 3
    check   r1, 3
    check   r2, 1
    check   lp_count, 0

    mov     r4, loop_far
    bl      run_loop
    check   r0, 3
    check   r1, 3
    check   r2, 3
    check   lp_count, 0

    test_end

    .align  4
run_loop:
    mov     r0, 0
    mov     r1, 0
    mov     r2, 0
    mov     lp_count, 3
    lp      loop_near
    add     r0, r0, 1
    sr      r4, [lp_end]
    add     r1, r1, 1
loop_near:
    add     r2, r2, 1
loop_far:
    j       [blink]
