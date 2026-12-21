/*
 * Zero overhead loop: an inner loop inside of an outer one. The inner loop
 * overwrites LP_START, LP_END and LP_COUNT, so the outer loop saves them
 * before it and restores them after, as the PRM says.
 */

#include "macros.inc"

    test_begin

    mov     r0, 0
    mov     r1, 0
    mov     lp_count, 3
    lp      outer_end
    /* Save the outer loop */
    mov     r4, lp_count
    lr      r5, [lp_start]
    lr      r6, [lp_end]
    /* The inner loop */
    mov     lp_count, 2
    lp      inner_end
    add     r0, r0, 1
    add     r0, r0, 1
inner_end:
    /* Restore the outer loop */
    sr      r5, [lp_start]
    sr      r6, [lp_end]
    mov     lp_count, r4
    add     r1, r1, 1
outer_end:
    check   r0, 12
    check   r1, 3
    check   lp_count, 0

    test_end
