/*
 * Branches: B, BL, B_S, BL_S, BRcc, BRcc_S, BBITn, BI, BIH and DBNZ,
 * with and without a delay slot
 *
 * Every branch checks the flags are not changed and, for the branches with
 * a link, blink.
 */

#include "macros.inc"

    test_begin

    /* b: forward */
    test_br b, TAKEN
    test_br b, TAKEN, 0

    /* b.cc: all condition codes with all the flags */
    test_all_cc test_cc_all, b., ""

    /* The aliases of the condition codes */
    test_cc_all b., z, "", "cZ == 1"
    test_cc_all b., nz, "", "cZ == 0"
    test_cc_all b., p, "", "cN == 0"
    test_cc_all b., n, "", "cN == 1"
    test_cc_all b., c, "", "cC == 1"
    test_cc_all b., nc, "", "cC == 0"
    test_cc_all b., lo, "", "cC == 1"
    test_cc_all b., hs, "", "cC == 0"
    test_cc_all b., v, "", "cV == 1"
    test_cc_all b., nv, "", "cV == 0"

    /* b: a loop */
    mov     r1, 0
    mov     r2, 5
1:  add     r1, r1, 1
    sub.f   r2, r2, 1
    bne     1b
    check   r1, 5
    check   r2, 0

    /* The flags of a real subtraction */
    test_sub_br beq, 5, 5, TAKEN
    test_sub_br beq, 5, 6, SKIPPED
    test_sub_br blo, 1, 2, TAKEN
    test_sub_br blo, 2, 1, SKIPPED
    test_sub_br bmi, 1, 2, TAKEN
    test_sub_br bmi, 2, 1, SKIPPED
    test_sub_br bvs, 0x80000000, 1, TAKEN
    test_sub_br bvs, 5, 1, SKIPPED
    test_sub_br blt, 0x80000000, 1, TAKEN
    test_sub_br blt, 1, 0x80000000, SKIPPED
    test_sub_br bhs, 3, 3, TAKEN
    test_sub_br bhs, 3, 4, SKIPPED
    test_sub_br bhi, 4, 3, TAKEN
    test_sub_br bhi, 3, 3, SKIPPED

    /* b_s, bcc_s */
    test_br b_s, TAKEN
    test_br b_s, TAKEN, 0
    test_cc_all b, eq, _s, "cZ == 1"
    test_cc_all b, ne, _s, "cZ == 0"
    test_cc_all b, gt, _s, "(cZ == 0) && (cN == cV)"
    test_cc_all b, ge, _s, "cN == cV"
    test_cc_all b, lt, _s, "cN != cV"
    test_cc_all b, le, _s, "(cZ == 1) || (cN != cV)"
    test_cc_all b, hi, _s, "(cC == 0) && (cZ == 0)"
    test_cc_all b, hs, _s, "cC == 0"
    test_cc_all b, lo, _s, "cC == 1"
    test_cc_all b, ls, _s, "(cC == 1) || (cZ == 1)"

    /* bl: blink is the address after the branch */
    test_br bl, TAKEN, F_ZNCV, , 1
    test_br bl, TAKEN, 0, , 1
    test_all_cc test_cc_all, bl., "", , 1

    /* bl_s */
    test_br bl_s, TAKEN, F_ZNCV, , 1, 1
    test_br bl_s, TAKEN, 0, , 1, 1

    /* b.d: the delay slot is executed, 16-bit and 32-bit */
    mov     r1, 0
    mov     r2, 0xdead
    test_br b.d, TAKEN, F_ZNCV, "mov_s r1, r2"
    check   r1, 0xdead
    mov     r1, 0
    test_br b.d, TAKEN, F_ZNCV, "add r1, r1, 0x123"
    check   r1, 0x123

    /* bcc.d: the delay slot is executed if the branch is taken or not */
    mov     r1, 0
    mov     r2, 0xdead
    test_br beq.d, TAKEN, F_Z, "mov_s r1, r2"
    check   r1, 0xdead
    mov     r1, 0
    test_br beq.d, SKIPPED, 0, "mov_s r1, r2"
    check   r1, 0xdead
    mov     r1, 0
    test_br bne.d, TAKEN, 0, "add r1, r1, 0x123"
    check   r1, 0x123
    mov     r1, 0
    test_br bne.d, SKIPPED, F_Z, "add r1, r1, 0x123"
    check   r1, 0x123
    mov     r1, 0
    test_br bgt.d, TAKEN, 0, "mov_s r1, r2"
    check   r1, 0xdead
    mov     r1, 0
    test_br blt.d, SKIPPED, 0, "mov_s r1, r2"
    check   r1, 0xdead
    mov     r1, 0
    test_br bhi.d, SKIPPED, F_C, "add r1, r1, 0x123"
    check   r1, 0x123

    /* Two branches with a delay slot in a row */
    mov     r1, 0
    mov     r2, 0
    b.d     1f
    add     r1, r1, 1
    mov     r1, 0xbeef
1:  b.d     2f
    add     r2, r2, 1
    mov     r2, 0xbeef
2:  check   r1, 1
    check   r2, 1

    /* bne.d: a loop, the delay slot is executed in every iteration */
    mov     r1, 0
    mov     r2, 4
    mov     r3, 0
1:  add     r1, r1, 1
    sub.f   r2, r2, 1
    bne.d   1b
    add     r3, r3, 1
    check   r1, 4
    check   r3, 4

    /* bl.d: blink is the address after the delay slot */
    mov     r1, 0
    mov     r2, 0xabcd
    test_br bl.d, TAKEN, F_ZNCV, "mov_s r1, r2", 1
    check   r1, 0xabcd
    mov     r1, 0
    test_br bl.d, TAKEN, F_ZNCV, "add r1, r1, 0x456", 1
    check   r1, 0x456

    /* blcc.d: blink is not changed if the branch is not taken */
    mov     r1, 0
    mov     r2, 0xabcd
    test_br bleq.d, SKIPPED, 0, "mov_s r1, r2", 1
    check   r1, 0xabcd
    mov     r1, 0
    test_br bleq.d, TAKEN, F_Z, "mov_s r1, r2", 1
    check   r1, 0xabcd

    /* breq, brne, brlt, brge, brlo, brhs: two registers */
    test_br_rr breq, r1, r2, 5, 5, TAKEN
    test_br_rr breq, r1, r2, 5, 7, SKIPPED
    test_br_rr brne, r1, r2, 5, 7, TAKEN
    test_br_rr brne, r1, r2, 5, 5, SKIPPED
    test_br_rr brlt, r1, r2, 0xffffffff, 1, TAKEN
    test_br_rr brlt, r1, r2, 1, 0xffffffff, SKIPPED
    test_br_rr brlt, r1, r2, 5, 5, SKIPPED
    test_br_rr brge, r1, r2, 1, 0xffffffff, TAKEN
    test_br_rr brge, r1, r2, 5, 5, TAKEN
    test_br_rr brge, r1, r2, 0xffffffff, 1, SKIPPED
    test_br_rr brlo, r1, r2, 0, 1, TAKEN
    test_br_rr brlo, r1, r2, 0xfffffffe, 0xffffffff, TAKEN
    test_br_rr brlo, r1, r2, 0xffffffff, 1, SKIPPED
    test_br_rr brlo, r1, r2, 5, 5, SKIPPED
    test_br_rr brhs, r1, r2, 0xffffffff, 0, TAKEN
    test_br_rr brhs, r1, r2, 7, 7, TAKEN
    test_br_rr brhs, r1, r2, 0, 0xffffffff, SKIPPED
    test_br_rr breq, r1, r1, 5, 5, TAKEN
    test_br_rr breq, r12, r13, 0x80000000, 0x80000000, TAKEN
    test_br_rr brlt, r12, r13, 0x80000000, 0x7fffffff, TAKEN
    test_br_rr brlo, r12, r13, 0x80000000, 0x7fffffff, SKIPPED

    /* brcc b, u6 */
    test_br_ri breq, r1, 7, 7, TAKEN
    test_br_ri breq, r1, 7, 8, SKIPPED
    test_br_ri breq, r1, 0, 0, TAKEN
    test_br_ri brne, r1, 7, 3, TAKEN
    test_br_ri brne, r1, 0, 1, TAKEN
    test_br_ri brne, r1, 7, 7, SKIPPED
    test_br_ri brlt, r1, 63, 0xffffffff, TAKEN
    test_br_ri brlt, r1, 63, 100, SKIPPED
    test_br_ri brge, r1, 63, 63, TAKEN
    test_br_ri brge, r1, 63, 62, SKIPPED
    test_br_ri brlo, r1, 63, 1, TAKEN
    test_br_ri brlo, r1, 63, 0xffffffff, SKIPPED
    test_br_ri brhs, r1, 63, 0xffffffff, TAKEN
    test_br_ri brhs, r1, 63, 62, SKIPPED

    /* brcc with a LIMM in c and in b */
    test_br_ri breq, r1, 0x12345678, 0x12345678, TAKEN
    test_br_ri breq, r1, 0x12345678, 0x12345679, SKIPPED
    test_br_ri brne, r1, 0xdeadbeef, 0x12345678, TAKEN
    test_br_ri brlt, r1, 0x12345678, 0xdeadbeef, TAKEN
    test_br_ri brhs, r1, 0x12345678, 0xdeadbeef, TAKEN
    test_br_ri brlo, r1, 0x12345678, 0xdeadbeef, SKIPPED
    test_br_ir breq, 0x12345678, r2, 0x12345678, TAKEN
    test_br_ir breq, 0x12345678, r2, 0x12345679, SKIPPED
    test_br_ir brhs, 0xcafebabe, r2, 1, TAKEN
    test_br_ir brlt, 0xcafebabe, r2, 1, TAKEN
    test_br_ir brge, 0xcafebabe, r2, 1, SKIPPED

    /* brcc: the flags are not changed */
    test_br_rr breq, r1, r2, 5, 5, TAKEN, F_N | F_C
    test_br_rr breq, r1, r2, 5, 6, SKIPPED, F_Z | F_V
    test_br_rr brlo, r1, r2, 1, 2, TAKEN, 0
    test_br_rr brlo, r1, r2, 2, 1, SKIPPED, F_ZNCV

    /* brcc: backward loops */
    mov     r1, 0
    mov     r10, 4
1:  add     r1, r1, 1
    sub     r10, r10, 1
    brne    r10, 0, 1b
    check   r1, 4
    mov     r1, 0
    mov     r10, 3
1:  add     r1, r1, 1
    sub     r10, r10, 1
    brge    r10, 0, 1b
    check   r1, 4
    mov     r1, 0
    mov     r10, 0
1:  add     r1, r1, 1
    add     r10, r10, 1
    brlo    r10, 5, 1b
    check   r1, 5

    /* brcc.d */
    mov     r1, 0
    mov     r2, 0xdead
    test_br_rr breq.d, r3, r11, 5, 5, TAKEN, F_ZNCV, "mov_s r1, r2"
    check   r1, 0xdead
    mov     r1, 0
    test_br_rr brne.d, r3, r11, 5, 7, TAKEN, F_ZNCV, "add r1, r1, 0x123"
    check   r1, 0x123
    mov     r1, 0
    test_br_rr brge.d, r3, r11, 0xffffffff, 1, SKIPPED, F_ZNCV, "mov_s r1, r2"
    check   r1, 0xdead
    mov     r1, 0
    test_br_ri breq.d, r3, 5, 5, TAKEN, F_N | F_C, "add r1, r1, 1"
    check   r1, 1
    mov     r1, 0
    test_br_ri breq.d, r3, 7, 5, SKIPPED, F_N | F_V, "add r1, r1, 1"
    check   r1, 1

    /* brcc.d: a loop, the delay slot is executed in every iteration */
    mov     r1, 0
    mov     r2, 5
1:  add     r1, r1, 1
    brne.d  r2, 0, 1b
    sub     r2, r2, 1
    check   r1, 6
    check   r2, 0xffffffff

#ifdef __ARC64_ARCH64__
#define BREQ_S breql_s
#define BRNE_S brnel_s
#else
#define BREQ_S breq_s
#define BRNE_S brne_s
#endif

    /* breq_s, brne_s: b, 0 */
    test_br_ri BREQ_S, r1, 0, 0, TAKEN
    test_br_ri BREQ_S, r1, 0, 5, SKIPPED
    test_br_ri BREQ_S, r12, 0, 0, TAKEN
    test_br_ri BRNE_S, r1, 0, 5, TAKEN
    test_br_ri BRNE_S, r1, 0, 0, SKIPPED
    test_br_ri BRNE_S, r1, 0, 0xffffffff, TAKEN
    test_br_ri BREQ_S, r1, 0, 0, TAKEN, 0
    test_br_ri BRNE_S, r1, 0, 5, TAKEN, F_ZNCV

    /* brne_s: a loop */
    mov     r1, 3
    mov     r2, 0
1:  add     r2, r2, 1
    sub     r1, r1, 1
    BRNE_S  r1, 0, 1b
    check   r2, 3

    /* bbit0, bbit1: b, u6 */
    test_br_ri bbit0, r1, 0, 0, TAKEN
    test_br_ri bbit0, r1, 7, 0, TAKEN
    test_br_ri bbit0, r1, 31, 0, TAKEN
    test_br_ri bbit0, r1, 0, 0xffffffff, SKIPPED
    test_br_ri bbit0, r1, 16, 0xffffffff, SKIPPED
    test_br_ri bbit0, r1, 31, 0xffffffff, SKIPPED
    test_br_ri bbit0, r1, 0, 0x55555555, SKIPPED
    test_br_ri bbit0, r1, 1, 0x55555555, TAKEN
    test_br_ri bbit0, r1, 30, 0x55555555, SKIPPED
    test_br_ri bbit0, r1, 31, 0x55555555, TAKEN
    test_br_ri bbit0, r1, 0, 0xaaaaaaaa, TAKEN
    test_br_ri bbit0, r1, 1, 0xaaaaaaaa, SKIPPED
    test_br_ri bbit0, r1, 31, 0x80000000, SKIPPED
    test_br_ri bbit0, r1, 30, 0x80000000, TAKEN
    test_br_ri bbit1, r1, 0, 0, SKIPPED
    test_br_ri bbit1, r1, 31, 0, SKIPPED
    test_br_ri bbit1, r1, 0, 0xffffffff, TAKEN
    test_br_ri bbit1, r1, 16, 0xffffffff, TAKEN
    test_br_ri bbit1, r1, 31, 0xffffffff, TAKEN
    test_br_ri bbit1, r1, 0, 0x55555555, TAKEN
    test_br_ri bbit1, r1, 1, 0x55555555, SKIPPED
    test_br_ri bbit1, r1, 30, 0x55555555, TAKEN
    test_br_ri bbit1, r1, 31, 0x55555555, SKIPPED
    test_br_ri bbit1, r1, 1, 0xaaaaaaaa, TAKEN
    test_br_ri bbit1, r1, 31, 0x80000000, TAKEN
    test_br_ri bbit1, r1, 0, 0x80000000, SKIPPED

    /* bbit0, bbit1: b, c, only c & 31 is used */
    test_br_rr bbit0, r1, r2, 0x55555555, 1, TAKEN
    test_br_rr bbit0, r1, r2, 0x55555555, 0, SKIPPED
    test_br_rr bbit1, r1, r2, 0x55555555, 0, TAKEN
    test_br_rr bbit1, r1, r2, 0x55555555, 1, SKIPPED
    test_br_rr bbit0, r1, r2, 0x80000000, 30, TAKEN
    test_br_rr bbit1, r1, r2, 0x80000000, 31, TAKEN
    test_br_rr bbit1, r1, r2, 0x55555555, 32, TAKEN
    test_br_rr bbit0, r1, r2, 0x55555555, 33, TAKEN
    test_br_rr bbit1, r1, r2, 0x55555555, 64, TAKEN
    test_br_rr bbit0, r1, r2, 0x55555555, 0xff, TAKEN
    test_br_rr bbit1, r1, r2, 0xffffffff, 0x100, TAKEN
    test_br_rr bbit0, r1, r2, 0, 0xffffffff, TAKEN
    test_br_rr bbit1, r1, r2, 0x80000000, 0xffffffff, TAKEN
    test_br_rr bbit0, r1, r2, 0x80000000, 0xffffffff, SKIPPED
    test_br_rr bbit0, r1, r2, 0xcafebabe, 5, SKIPPED
    test_br_rr bbit1, r1, r2, 0x12345678, 0x100, SKIPPED

    /* bbit0, bbit1: a LIMM in c and in b */
    test_br_ri bbit1, r1, 0x100, 0x55555555, TAKEN
    test_br_ri bbit0, r1, 0x100, 0xaaaaaaaa, TAKEN
    test_br_ri bbit0, r1, 0x100, 0x55555555, SKIPPED
    test_br_ri bbit1, r1, 0x3f, 0x80000000, TAKEN
    test_br_ir bbit1, 0x12345680, r2, 7, TAKEN
    test_br_ir bbit0, 0x12345680, r2, 7, SKIPPED
    test_br_ir bbit1, 0x80000000, r2, 31, TAKEN

    /* bbit0, bbit1: the flags are not changed */
    test_br_ri bbit0, r1, 0, 0, TAKEN, F_N | F_C
    test_br_ri bbit0, r1, 0, 1, SKIPPED, F_Z
    test_br_ri bbit1, r1, 31, 0xffffffff, TAKEN, F_N | F_V
    test_br_ri bbit1, r1, 0, 0, SKIPPED, F_ZNCV

    /* bbit: a backward branch */
    mov     r1, 0x80000000
    mov     r3, 0
    b       2f
1:  add     r3, r3, 1
    mov     r1, 0
2:  bbit1   r1, 31, 1b
    check   r3, 1

    /* bbit.d */
    mov     r1, 0
    mov     r2, 0xdead
    test_br_ri bbit1.d, r3, 31, 0x80000000, TAKEN, F_ZNCV, "mov_s r1, r2"
    check   r1, 0xdead
    mov     r1, 0
    test_br_ri bbit0.d, r3, 0, 0xfffffffe, TAKEN, F_ZNCV, "add r1, r1, 0x123"
    check   r1, 0x123
    mov     r1, 0
    test_br_ri bbit1.d, r3, 0, 0, SKIPPED, F_ZNCV, "mov_s r1, r2"
    check   r1, 0xdead
    mov     r1, 0
    test_br_ri bbit0.d, r3, 0, 0, TAKEN, F_N | F_C, "add r1, r1, 1"
    check   r1, 1
    mov     r1, 0
    test_br_ri bbit1.d, r3, 0, 0, SKIPPED, F_N | F_V, "add r1, r1, 1"
    check   r1, 1

    /* bbit1.d: a loop */
    mov     r2, 0x1f
    mov     r3, 0
1:  add     r3, r3, 1
    bbit1.d r2, 0, 1b
    lsr     r2, r2
    check   r3, 6
    check   r2, 0

    /* dbnz: the counter is decremented, and the branch is taken if the
     * result is not zero */
    mov     r1, 5
    test_br "dbnz r1,", TAKEN
    check   r1, 4
    mov     r1, 0x100
    test_br "dbnz r1,", TAKEN
    check   r1, 0xff
    mov     r1, 1
    test_br "dbnz r1,", SKIPPED
    check   r1, 0
    mov     r1, 0
    test_br "dbnz r1,", TAKEN
    check   r1, 0xffffffff
    mov     r3, 3
    test_br "dbnz r3,", TAKEN, F_N | F_C
    check   r3, 2
    mov     r8, 1
    test_br "dbnz r8,", SKIPPED, F_Z
    check   r8, 0
    mov     r1, 3
    test_br "dbnz r1,", TAKEN, F_V
    check   r1, 2

    /* dbnz: loops */
    mov     r0, 5
    mov     r1, 0
1:  add     r1, r1, 1
    dbnz    r0, 1b
    check   r0, 0
    check   r1, 5
    mov     r0, 1
    mov     r1, 0
1:  add     r1, r1, 1
    dbnz    r0, 1b
    check   r0, 0
    check   r1, 1
    mov     r3, 4
    mov     r1, 0
1:  add     r1, r1, 1
    dbnz    r3, 1b
    check   r3, 0
    check   r1, 4

    /* dbnz: a forward branch */
    mov     r0, 4
    mov     r1, 0
    mov     r2, 0
1:  dbnz    r0, 2f
    add     r2, r2, 1
    b       3f
2:  add     r1, r1, 1
    b       1b
3:  check   r0, 0
    check   r1, 3
    check   r2, 1

    /* dbnz: a long forward and a long backward branch */
    mov     r0, 2
    mov     r24, 0xcafe
    dbnz    r0, 1f
    .rept 10
    mov     r24, 0xbeef
    .endr
    b       2f
1:  mov     r24, 0xdead
2:  check   r24, 0xdead
    check   r0, 1
    mov     r0, 3
    mov     r1, 0
1:  add     r1, r1, 1
    .rept 10
    mov     r24, 0
    .endr
    dbnz    r0, 1b
    check   r0, 0
    check   r1, 3

    /* dbnz.d: the delay slot is executed if the branch is taken or not */
    mov     r1, 0
    mov     r5, 5
    test_br "dbnz.d r5,", TAKEN, F_ZNCV, "mov_s r1, 0x11"
    check   r5, 4
    check   r1, 0x11
    mov     r1, 0
    mov     r5, 1
    test_br "dbnz.d r5,", SKIPPED, F_ZNCV, "mov_s r1, 0x22"
    check   r5, 0
    check   r1, 0x22
    mov     r1, 0
    mov     r5, 0
    test_br "dbnz.d r5,", TAKEN, F_ZNCV, "mov_s r1, 0x44"
    check   r5, 0xffffffff
    check   r1, 0x44
    mov     r1, 0
    mov     r5, 3
    test_br "dbnz.d r5,", TAKEN, F_ZNCV, "add r1, r1, 0x123"
    check   r5, 2
    check   r1, 0x123
    mov     r1, 0
    mov     r5, 2
    test_br "dbnz.d r5,", TAKEN, F_N | F_C, "mov_s r1, 0x66"
    check   r5, 1
    check   r1, 0x66
    mov     r1, 0
    mov     r5, 1
    test_br "dbnz.d r5,", SKIPPED, F_Z, "mov_s r1, 0x77"
    check   r5, 0
    check   r1, 0x77

    /* dbnz.d: a loop, the delay slot is executed in every iteration */
    mov     r0, 4
    mov     r1, 0
    mov     r2, 0
1:  add     r1, r1, 1
    dbnz.d  r0, 1b
    add     r2, r2, 1
    check   r0, 0
    check   r1, 4
    check   r2, 4

/* BI and BIH are not in ARC EM */
#ifndef __ARCEM__
    /* bi [c]: pc = next pc + (c << 2), each table entry is 4 bytes */
    test_bi "mov r1, 0", "[r1]", 4, 0xa0
    test_bi "mov r1, 1", "[r1]", 4, 0xa1
    test_bi "mov r1, 2", "[r1]", 4, 0xa2
    test_bi "mov r1, 3", "[r1]", 4, 0xa3
    test_bi "mov r1, 4", "[r1]", 6, 0xa4
    test_bi "mov r17, 1", "[r17]", 3, 0xa1
    test_bi "", "[2]", 4, 0xa2

    /* bih [c]: pc = next pc + (c << 1), each table entry is 2 bytes */
    test_bih "mov r1, 0", "[r1]", 4, 0xa0
    test_bih "mov r1, 1", "[r1]", 4, 0xa1
    test_bih "mov r1, 2", "[r1]", 4, 0xa2
    test_bih "mov r1, 5", "[r1]", 7, 0xa5
    test_bih "mov r17, 2", "[r17]", 3, 0xa2
    test_bih "", "[2]", 4, 0xa2
#endif

    test_end
