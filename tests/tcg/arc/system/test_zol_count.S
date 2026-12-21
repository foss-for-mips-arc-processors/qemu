/*
 * Zero overhead loop: the body runs LP_COUNT times, LP_COUNT is 0 after the
 * loop. Bodies end with a 32-bit, a 16-bit and a 32-bit instruction with LIMM.
 */

#include "macros.inc"

    test_begin

    /* One iteration, the loop is not taken back */
    mov     r0, 0
    mov     lp_count, 1
    lp      end1
    add     r0, r0, 1
    add     r1, r1, 1
end1:
    check   r0, 1
    check   lp_count, 0

    /* Five iterations, the last instruction is 32-bit */
    mov     r0, 0
    mov     lp_count, 5
    lp      end2
    add     r1, r1, 1
    add     r0, r0, 1
end2:
    check   r0, 5
    check   lp_count, 0

    /* The last instruction is 16-bit */
    mov     r0, 0
    mov     lp_count, 3
    lp      end3
    add     r1, r1, 1
    add_s   r0, r0, 1
end3:
    check   r0, 3
    check   lp_count, 0

    /* The last instruction is 32-bit with LIMM */
    mov     r0, 0
    mov     lp_count, 4
    lp      end4
    add     r1, r1, 1
    add     r0, r0, 0x10000
end4:
    check   r0, 0x40000
    check   lp_count, 0

    /* The code after the loop is not repeated */
    mov     r0, 0
    mov     lp_count, 2
    lp      end5
    add     r1, r1, 1
    add     r1, r1, 1
end5:
    add     r0, r0, 1
    check   r0, 1

    test_end
