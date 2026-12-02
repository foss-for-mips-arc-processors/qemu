/*
 * SUB, SBC, SUB1, SUB2, SUB3 and their 16-bit forms
 */

#include "macros.inc"

    test_begin

    /* sub a, b, c */
    test_rrr sub, r0, r1, r2, 12, 5, F_ZNCV, 7, F_ZNCV

    /* sub a, b, u6 */
    test_rri sub, r0, r1, 30, 100, F_ZNCV, 70, F_ZNCV
    test_rri sub, r0, r1, 63, 100, F_ZNCV, 37, F_ZNCV
    test_rri sub, r0, r1, 1, 0, F_ZNCV, 0xffffffff, F_ZNCV
    test_rri sub, r0, r1, 1, 0x80000000, F_ZNCV, 0x7fffffff, F_ZNCV

    /* sub b, b, s12 */
    test_rri sub, r1, r1, 1000, 5000, F_ZNCV, 4000, F_ZNCV
    test_rri sub, r1, r1, 2047, 3000, F_ZNCV, 953, F_ZNCV
    test_rri sub, r1, r1, -100, 500, F_ZNCV, 600, F_ZNCV
    test_rri sub, r1, r1, -2048, 0, F_ZNCV, 2048, F_ZNCV

    /* sub a, b, limm */
    test_rri sub, r0, r1, 0x10000000, 0x12345678, F_ZNCV, 0x02345678, F_ZNCV
    test_rri sub, r0, r1, 0x12345678, 0xffffffff, F_ZNCV, 0xedcba987, F_ZNCV
    test_rri sub, r0, r1, 0x12345678, 0x12345678, F_ZNCV, 0, F_ZNCV
    test_rri sub, r0, r1, 0xffffffff, 0x7fffffff, F_ZNCV, 0x80000000, F_ZNCV

    /* sub a, limm, c */
    test_rir sub, r0, 0x12345600, r2, 0x100, F_ZNCV, 0x12345500, F_ZNCV

    /* sub.f: C is the borrow */
    test_rrr sub.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    test_rrr sub.f, r0, r1, r2, 1, 2, F_ZNCV, 0xffffffff, F_N | F_C
    test_rrr sub.f, r0, r1, r2, 2, 1, F_ZNCV, 1, 0
    test_rrr sub.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z
    test_rrr sub.f, r0, r1, r2, 0, 1, F_ZNCV, 0xffffffff, F_N | F_C
    test_rrr sub.f, r0, r1, r2, 0x80000000, 1, F_ZNCV, 0x7fffffff, F_V
    test_rrr sub.f, r0, r1, r2, 0x7fffffff, 0xffffffff, F_ZNCV, \
             0x80000000, F_N | F_C | F_V
    test_rrr sub.f, r0, r1, r2, 0xfffffffe, 0xffffffff, F_ZNCV, \
             0xffffffff, F_N | F_C
    test_rri sub.f, r0, r1, 0x12345678, 0x12345678, F_ZNCV, 0, F_Z
    test_rri sub.f, r1, r1, -5, 5, F_ZNCV, 10, F_C

    /* sub.cc b, b, u6: the result is b when the condition is false */
    test_rri sub.eq, r0, r0, 7, 100, F_Z, 93, F_Z
    test_rri sub.eq, r0, r0, 7, 100, 0, 100, 0
    test_rri sub.ne, r0, r0, 1, 50, 0, 49, 0
    test_rri sub.ne, r0, r0, 1, 50, F_Z, 50, F_Z
    test_rri sub.mi, r0, r0, 100, 1000, F_N, 900, F_N
    test_rri sub.mi, r0, r0, 100, 1000, 0, 1000, 0
    test_rri sub.cs, r0, r0, 0x12345670, 0x12345678, F_C, 8, F_C
    test_rri sub.cs, r0, r0, 0x12345670, 0x12345678, 0, 0x12345678, 0

    /* subN a, b, c: a = b - (c << N) */
    test_rrr sub1, r0, r1, r2, 100, 3, F_ZNCV, 94, F_ZNCV
    test_rri sub1, r0, r1, 5, 100, F_ZNCV, 90, F_ZNCV
    test_rri sub1, r1, r1, 100, 1000, F_ZNCV, 800, F_ZNCV
    test_rri sub1, r0, r1, 0x40000000, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_rrr sub1.f, r0, r1, r2, 8, 4, F_ZNCV, 0, F_Z
    test_rrr sub1.f, r0, r1, r2, 0, 1, F_ZNCV, 0xfffffffe, F_N | F_C
    test_rri sub1.eq, r0, r0, 5, 100, F_Z, 90, F_Z
    test_rri sub1.eq, r0, r0, 5, 100, 0, 100, 0

    test_rrr sub2, r0, r1, r2, 100, 3, F_ZNCV, 88, F_ZNCV
    test_rri sub2, r0, r1, 10, 200, F_ZNCV, 160, F_ZNCV
    test_rri sub2, r0, r1, 0x10000000, 0xffffffff, F_ZNCV, 0xbfffffff, F_ZNCV
    test_rrr sub2.f, r0, r1, r2, 16, 4, F_ZNCV, 0, F_Z
    test_rrr sub2.f, r0, r1, r2, 0x80000000, 0x20000000, F_ZNCV, 0, F_Z
    test_rri sub2.eq, r0, r0, 1, 50, 0, 50, 0

    test_rrr sub3, r0, r1, r2, 100, 3, F_ZNCV, 76, F_ZNCV
    test_rri sub3, r0, r1, 10, 1000, F_ZNCV, 920, F_ZNCV
    test_rri sub3, r1, r1, 100, 1024, F_ZNCV, 224, F_ZNCV
    test_rri sub3, r0, r1, 0x10000000, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_rrr sub3.f, r0, r1, r2, 32, 4, F_ZNCV, 0, F_Z
    test_rrr sub3.f, r0, r1, r2, 0, 1, F_ZNCV, 0xfffffff8, F_N | F_C
    test_rri sub3.cs, r0, r0, 1, 1000, F_C, 992, F_C

    /* sbc a, b, c: a = b - c - C */
    test_rrr sbc, r0, r1, r2, 12, 5, 0, 7, 0
    test_rrr sbc, r0, r1, r2, 12, 5, F_C, 6, F_C
    test_rrr sbc, r0, r1, r2, 5, 5, F_C, 0xffffffff, F_C
    test_rrr sbc, r0, r1, r2, 5, 5, 0, 0, 0
    test_rrr sbc, r1, r1, r2, 100, 7, F_C, 92, F_C
    test_rrr sbc, r1, r1, r1, 0xcafebabe, 0xcafebabe, F_C, 0xffffffff, F_C
    test_rrr sbc, r1, r1, r1, 0xcafebabe, 0xcafebabe, 0, 0, 0

    /* sbc a, b, u6 */
    test_rri sbc, r0, r1, 30, 100, 0, 70, 0
    test_rri sbc, r0, r1, 30, 100, F_C, 69, F_C
    test_rri sbc, r0, r1, 63, 100, F_C, 36, F_C
    test_rri sbc, r0, r1, 0, 100, F_C, 99, F_C
    test_rri sbc, r0, r1, 0, 100, 0, 100, 0
    test_rri sbc, r0, r1, 1, 0, 0, 0xffffffff, 0
    test_rri sbc, r0, r1, 1, 0, F_C, 0xfffffffe, F_C
    test_rri sbc, r1, r1, 5, 50, F_C, 44, F_C

    /* sbc b, b, s12 */
    test_rri sbc, r1, r1, 100, 1000, 0, 900, 0
    test_rri sbc, r1, r1, 100, 1000, F_C, 899, F_C
    test_rri sbc, r1, r1, -100, 5, 0, 105, 0
    test_rri sbc, r1, r1, -100, 5, F_C, 104, F_C
    test_rri sbc, r1, r1, -2048, 0, 0, 2048, 0
    test_rri sbc, r1, r1, 2047, 5000, F_C, 2952, F_C

    /* sbc a, b, limm */
    test_rri sbc, r0, r1, 0x10000000, 0x12345678, 0, 0x02345678, 0
    test_rri sbc, r0, r1, 0x10000000, 0x12345678, F_C, 0x02345677, F_C
    test_rri sbc, r0, r1, 0x12345678, 0xffffffff, F_C, 0xedcba986, F_C

    /* sbc a, limm, c */
    test_rir sbc, r0, 0x12345600, r2, 0x100, 0, 0x12345500, 0
    test_rir sbc, r0, 0x12345600, r2, 0x100, F_C, 0x123454ff, F_C

    /* sbc.f: the other flags are set too, so the checks see their update */
    test_rrr sbc.f, r0, r1, r2, 5, 5, F_Z | F_N | F_V, 0, F_Z
    test_rrr sbc.f, r0, r1, r2, 5, 5, F_ZNCV, 0xffffffff, F_N | F_C
    test_rrr sbc.f, r0, r1, r2, 1, 0, F_Z | F_N | F_V, 1, 0
    test_rrr sbc.f, r0, r1, r2, 1, 0, F_ZNCV, 0, F_Z
    test_rrr sbc.f, r0, r1, r2, 0, 0, F_ZNCV, 0xffffffff, F_N | F_C
    /* Only the carry in makes it overflow */
    test_rrr sbc.f, r0, r1, r2, 0x80000000, 0, F_ZNCV, 0x7fffffff, F_V
    test_rrr sbc.f, r0, r1, r2, 0x80000000, 1, F_Z | F_N | F_V, \
             0x7fffffff, F_V
    test_rrr sbc.f, r0, r1, r2, 0x7fffffff, 0xffffffff, F_Z | F_N | F_V, \
             0x80000000, F_N | F_C | F_V
    test_rrr sbc.f, r0, r1, r2, 0xffffffff, 0xffffffff, F_ZNCV, \
             0xffffffff, F_N | F_C
    test_rri sbc.f, r0, r1, 0x12345678, 0x12345678, F_Z | F_N | F_V, 0, F_Z
    test_rrr sbc.f, r1, r1, r2, 7, 3, F_ZNCV, 3, 0
    test_rri sbc.f, r1, r1, -3, 5, F_ZNCV, 7, F_C

    /* sbc.cc */
    test_rrr sbc.eq, r0, r0, r1, 100, 7, F_Z, 93, F_Z
    test_rrr sbc.eq, r0, r0, r1, 100, 7, 0, 100, 0
    test_rrr sbc.ne, r0, r0, r1, 200, 50, 0, 150, 0
    test_rrr sbc.ne, r0, r0, r1, 200, 50, F_Z, 200, F_Z
    /* For .cs the condition and the carry in are the same flag */
    test_rri sbc.cs, r0, r0, 5, 0x10, F_C, 0xa, F_C
    test_rri sbc.cs, r0, r0, 5, 0x10, 0, 0x10, 0
    test_rri sbc.cc, r0, r0, 5, 0x10, 0, 0xb, 0
    test_rri sbc.cs, r0, r0, 0x12345670, 0x12345678, F_C, 7, F_C
    test_rrr sbc.mi, r0, r0, r1, 100, 7, F_N | F_C, 92, F_N | F_C
    test_rrr sbc.vs, r0, r0, r1, 50, 5, F_N | F_V, 45, F_N | F_V

/*
 * 64-bit subtraction with sub.f and sbc.f:
 * r1:r0 = \ahi:\alo - \bhi:\blo
 */
.macro test_sub64 ahi, alo, bhi, blo, rhi, rlo, fout
    mov     r0, \alo
    mov     r1, \ahi
    mov     r2, \blo
    mov     r3, \bhi
    sub.f   r0, r0, r2
    sbc.f   r1, r1, r3
    check_flags \fout
    check   r0, \rlo
    check   r1, \rhi
.endm

    test_sub64 1, 0, 0, 1, 0, 0xffffffff, F_Z
    test_sub64 0x12345678, 0x9abcdef0, 0, 1, 0x12345678, 0x9abcdeef, 0
    test_sub64 2, 5, 1, 5, 1, 0, 0
    test_sub64 1, 0, 0, 0, 1, 0, 0
    test_sub64 0, 0, 1, 0, 0xffffffff, 0, F_N | F_C

#ifndef __ARCEM__
    /* GAS does not recognize these instructions for ARC EM */
    test_rrr sub_s, r3, r1, r2, 100, 23, F_ZNCV, 77, F_ZNCV
    test_rrr sub_s, r3, r1, r2, 5, 10, F_ZNCV, 0xfffffffb, F_ZNCV
    test_rrr sub_s, r14, r12, r13, 0x1000, 0x100, F_ZNCV, 0xf00, F_ZNCV
#endif

    /* sub_s b, b, c */
    test_rrr sub_s, r1, r1, r2, 100, 23, F_ZNCV, 77, F_ZNCV
    test_rrr sub_s, r1, r1, r2, 5, 10, F_ZNCV, 0xfffffffb, F_ZNCV
    test_rrr sub_s, r12, r12, r13, 0x1000, 0x100, F_ZNCV, 0xf00, F_ZNCV
    test_rrr sub_s, r1, r1, r1, 0xdeadbeef, 0xdeadbeef, F_ZNCV, 0, F_ZNCV

    /* sub_s.ne b, b, b */
    test_rrr sub_s.ne, r1, r1, r1, 0xdeadbeef, 0xdeadbeef, 0, 0, 0
    test_rrr sub_s.ne, r12, r12, r12, 0xcafe, 0xcafe, 0, 0, 0
    test_rrr sub_s.ne, r1, r1, r1, 0x12345678, 0x12345678, F_Z, \
             0x12345678, F_Z

#ifndef __ARCV3__
    /* sub_s c, b, u3 */
    test_rri sub_s, r2, r1, 0, 100, F_ZNCV, 100, F_ZNCV
    test_rri sub_s, r2, r1, 7, 100, F_ZNCV, 93, F_ZNCV
    test_rri sub_s, r2, r1, 7, 5, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rri sub_s, r13, r12, 4, 0x1000, F_ZNCV, 0xffc, F_ZNCV
#endif

    /* sub_s b, b, u5 */
    test_rri sub_s, r1, r1, 8, 100, F_ZNCV, 92, F_ZNCV
    test_rri sub_s, r1, r1, 31, 100, F_ZNCV, 69, F_ZNCV
    test_rri sub_s, r1, r1, 9, 0, F_ZNCV, 0xfffffff7, F_ZNCV
    test_rri sub_s, r12, r12, 16, 0x1000, F_ZNCV, 0xff0, F_ZNCV

    /* sub_s sp, sp, u7 */
    test_rri SUB_S_SP, sp, sp, 0, 0x10000, F_ZNCV, 0x10000, F_ZNCV
    test_rri SUB_S_SP, sp, sp, 4, 0x10000, F_ZNCV, 0xfffc, F_ZNCV
    test_rri SUB_S_SP, sp, sp, 124, 0x10000, F_ZNCV, 0xff84, F_ZNCV

    test_end
