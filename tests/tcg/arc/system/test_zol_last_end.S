/*
 * Zero overhead loop: the last instruction of the loop writes LP_END. The
 * loop end is detected with the old LP_END, then the loop end is moved
 * after "add r1" and the 2nd iteration includes it.
 */

#include "macros.inc"

    test_begin

    mov     r0, 0
    mov     r1, 0
    mov     r4, loop_far
    mov     lp_count, 2
    lp      loop_near
    add     r0, r0, 1
    sr      r4, [lp_end]
loop_near:
    add     r1, r1, 1
loop_far:
    /*
     * 1st iteration: back to the start, LP_END = loop_far, LP_COUNT = 1.
     * 2nd iteration: "add r1" runs and the loop ends at loop_far.
     */
    check   r0, 2
    check   r1, 1
    check   lp_count, 0

    test_end
