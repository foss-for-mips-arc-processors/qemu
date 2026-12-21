/*
 * Zero overhead loop: the last instruction of the loop writes LP_START. The
 * loop end uses the old LP_START, the new one is used from the next
 * iteration.
 */

#include "macros.inc"

    test_begin

    mov     r0, 0
    mov     r1, 0
    mov     r4, second
    mov     lp_count, 3
    lp      loop_end
    add     r0, r0, 1
second:
    add     r1, r1, 1
    sr      r4, [lp_start]
loop_end:
    /* The 1st iteration goes to the old start, the 2nd to "second" */
    check   r0, 2
    check   r1, 3
    check   lp_count, 0

    test_end
