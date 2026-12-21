/*
 * Zero overhead loop: TRAP_S completes before its exception, so as the last
 * instruction of a loop it does the loop end. ERET is LP_START and LP_COUNT is
 * decremented, and in the last iteration ERET is the address after the loop. As
 * an instruction in the middle of a loop, ERET is the next instruction. The PRM
 * says the same ("Exception Return Address").
 *
 * The EV_Trap handler of exc_lib.c counts the traps, saves ERET and returns to
 * it. nSIM takes TRAP_S as a host call with -on nsim_emt, so this test does not
 * run on it, but the same was checked on nSIM without nsim_emt.
 */

#include "macros_exc.inc"

    test_begin

    bl      exc_init

    /* TRAP_S as the last instruction */
    exc_reset fail
    mov     r2, 0
    mov     r3, 0
    mov     lp_count, 3
    lp      1f
    add     r2, r2, 1
    trap_s  1
1:
    add     r3, r3, 1
    check   r2, 3
    check   r3, 1
    check   lp_count, 0
    ld      r0, [exc_count]
    check   r0, 3
    ld      r0, [exc_eret]
    check   r0, 1b

    /* TRAP_S in the middle of the loop */
    exc_reset fail
    mov     r2, 0
    mov     lp_count, 3
    lp      1f
    trap_s  1
    add     r2, r2, 1
1:
    check   r2, 3
    check   lp_count, 0
    ld      r0, [exc_count]
    check   r0, 3
    ld      r0, [exc_eret]
    check   r0, 1b - 4

    test_end
