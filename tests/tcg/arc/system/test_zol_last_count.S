/*
 * Zero overhead loop: the last instruction of the loop writes LP_COUNT. The
 * loop end uses the old LP_COUNT and the write wins over the decrement.
 * A conditional instruction that is not executed does not write it.
 */

#include "macros.inc"

    test_begin

    /*
     * sub lp_count: 4 iterations. The write of LP_COUNT - 1 wins, so
     * the decrement is not done twice.
     */
    mov     r0, 0
    mov     lp_count, 4
    lp      end1
    add     r0, r0, 1
    sub     lp_count, lp_count, 1
end1:
    check   r0, 4
    check   lp_count, 0

    /*
     * mov.eq lp_count, 3 is executed in the first iteration only. The old
     * LP_COUNT 5 goes back to the start, then LP_COUNT is 3: 4 iterations.
     */
    mov     r0, 0
    mov     lp_count, 5
    lp      end2
    add     r0, r0, 1
    cmp     r0, 1
    mov.eq  lp_count, 3
end2:
    check   r0, 4
    check   lp_count, 0

    /* The condition is never true, no write: 5 iterations */
    mov     r0, 0
    mov     lp_count, 5
    lp      end3
    add     r0, r0, 1
    cmp     r0, 100
    mov.eq  lp_count, 3
end3:
    check   r0, 5
    check   lp_count, 0

    test_end
