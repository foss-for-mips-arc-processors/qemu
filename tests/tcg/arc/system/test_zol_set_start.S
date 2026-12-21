/*
 * Zero overhead loop: LP_START is written by SR in the middle of the body, so
 * the next iterations start at "second" and "add r0" runs only in the first
 * one.
 */

#include "macros.inc"

    test_begin

    mov     r0, 0
    mov     r1, 0
    mov     r4, second
    mov     lp_count, 4
    lp      loop_end
    add     r0, r0, 1
second:
    add     r1, r1, 1
    sr      r4, [lp_start]
    add     r2, r2, 1
loop_end:
    check   r0, 1
    check   r1, 4
    check   lp_count, 0

    test_end
