/*
 * Zero overhead loop: the delay slot of a branch that is not taken is the last
 * instruction of the loop. STATUS32.DE is not set, so the delay slot is an
 * ordinary instruction and the loop end works, as on nSIM.
 */

#include "macros.inc"

    test_begin

    mov     r0, 0
    mov     r1, 0
    mov     r2, 0
    mov     lp_count, 3
    lp      end
    add     r0, r0, 1
    cmp     r0, r0
    bne.d   done
    add     r1, r1, 1
end = .
    add     r2, r2, 1
done:
    check   r0, 3
    check   r1, 3
    /* After the loop: the code that is next to the delay slot runs once */
    check   r2, 1
    check   lp_count, 0

    test_end
