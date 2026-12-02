/*
 * ADDL, ADCL, ADD1L, ADD2L, ADD3L and ADDL_S: 64-bit addition,
 * a = b + c, a = b + c + C for ADCL and a = b + (c << N) for ADDNL
 */

#include "macros64.inc"

    test_begin

    /* addl a, b, c */
    testl_rrr addl, r0, r1, r2, 5, 7, F_ZNCV, 12, F_ZNCV
    testl_rrr addl, r0, r1, r2, 0x1ffffffff, 1, F_ZNCV, 0x200000000, F_ZNCV
    testl_rrr addl, r0, r1, r2, 0x123456789abcdef0, 0x1111111122222222, \
             F_ZNCV, 0x23456789bcdf0112, F_ZNCV
    testl_rrr addl, r0, r1, r2, 0x7fffffff00000000, 0x100000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rrr addl, r0, r1, r2, 0x8000000080000000, 0x8000000080000000, \
             F_ZNCV, 0x100000000, F_ZNCV
    testl_rrr addl, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 0, F_ZNCV
    testl_rrr addl, r0, r1, r1, 0x4000000040000000, 0x4000000040000000, \
             F_ZNCV, 0x8000000080000000, F_ZNCV

    /* addl a, b, u6: u6 is zero-extended */
    testl_rri addl, r0, r1, 3, 0xffffffff, F_ZNCV, 0x100000002, F_ZNCV
    testl_rri addl, r0, r1, 63, 0, F_ZNCV, 63, F_ZNCV
    testl_rri addl, r0, r1, 63, 0xffffffffffffffc1, F_ZNCV, 0, F_ZNCV
    testl_rri addl, r0, r1, 1, 0x7fffffffffffffff, F_ZNCV, \
             0x8000000000000000, F_ZNCV

    /* addl b, b, s12: s12 is sign-extended */
    testl_rri addl, r1, r1, 2047, 0x7ffffffffffff801, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rri addl, r1, r1, -1, 0x100000000, F_ZNCV, 0xffffffff, F_ZNCV
    testl_rri addl, r1, r1, -100, 0x1000000000000000, F_ZNCV, \
             0xfffffffffffff9c, F_ZNCV
    testl_rri addl, r1, r1, -2048, 0, F_ZNCV, 0xfffffffffffff800, F_ZNCV

    /* addl a, b, limm: limm is zero-extended for 0x80000000..0xffffffff */
    testl_rri addl, r0, r1, 0x12345678, 0x1000000000, F_ZNCV, 0x1012345678, \
             F_ZNCV
    testl_rri addl, r0, r1, 0x80000000, 0x100000000, F_ZNCV, 0x180000000, \
             F_ZNCV
    testl_rri addl, r0, r1, 0xffffffff, 0x100000000, F_ZNCV, 0x1ffffffff, \
             F_ZNCV

    /* addl a, b, limm: limm is sign-extended for -0x80000000..0x7fffffff */
    testl_rri addl, r0, r1, 0x7fffffff, 0x100000000, F_ZNCV, 0x17fffffff, \
             F_ZNCV
    testl_rri addl, r0, r1, -1, 0x100000000, F_ZNCV, 0xffffffff, F_ZNCV
    testl_rri addl, r0, r1, -0x80000000, 0, F_ZNCV, 0xffffffff80000000, \
             F_ZNCV
    testl_rri addl, r0, r1, -0x12345678, 0x200000000, F_ZNCV, 0x1edcba988, \
             F_ZNCV

    /* addl a, limm, c */
    testl_rir addl, r0, 0x12345600, r2, 256, F_ZNCV, 0x12345700, F_ZNCV
    testl_rir addl, r0, 0xffffffff, r2, 0x100000000, F_ZNCV, 0x1ffffffff, \
             F_ZNCV
    testl_rir addl, r0, -5, r2, 0x500000005, F_ZNCV, 0x500000000, F_ZNCV
    testl_rir addl, r0, -0x80000000, r2, 0x80000000, F_ZNCV, 0, F_ZNCV

    /* addl.f: Z, N, C and V are for the 64-bit result */
    testl_rrr addl.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z
    testl_rrr addl.f, r0, r1, r2, 1, 2, F_ZNCV, 3, 0
    testl_rrr addl.f, r0, r1, r2, 0x7fffffffffffffff, 1, F_ZNCV, \
             0x8000000000000000, F_N | F_V
    testl_rrr addl.f, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 0, F_Z | F_C
    testl_rrr addl.f, r0, r1, r2, 0x8000000000000000, 0x8000000000000000, \
             F_ZNCV, 0, F_Z | F_C | F_V
    testl_rrr addl.f, r0, r1, r2, 0xfffffffffffffffe, 0xffffffffffffffff, \
             F_ZNCV, 0xfffffffffffffffd, F_N | F_C
    testl_rrr addl.f, r0, r1, r2, 0x8000000000000000, 0xffffffffffffffff, \
             F_ZNCV, 0x7fffffffffffffff, F_C | F_V
    testl_rrr addl.f, r0, r1, r2, 0x8000000000000001, 0xffffffffffffffff, \
             F_ZNCV, 0x8000000000000000, F_N | F_C

    /* addl.f: carries and signs at bit 31 are not C, N or V */
    testl_rrr addl.f, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 0x100000000, 0
    testl_rrr addl.f, r0, r1, r2, 0x7fffffff, 1, F_ZNCV, 0x80000000, 0
    testl_rrr addl.f, r0, r1, r2, 0x80000000, 0x80000000, F_ZNCV, \
             0x100000000, 0
    testl_rrr addl.f, r0, r1, r2, 0x80000000, 0, F_ZNCV, 0x80000000, 0

    /* addl.f: carry only out of bit 63 */
    testl_rrr addl.f, r0, r1, r2, 0xffffffff, 0xffffffff00000001, F_ZNCV, 0, \
             F_Z | F_C
    testl_rrr addl.f, r0, r1, r2, 0xc000000000000000, 0x4000000000000000, \
             F_ZNCV, 0, F_Z | F_C
    testl_rri addl.f, r1, r1, -5, 5, F_ZNCV, 0, F_Z | F_C
    testl_rri addl.f, r0, r1, 63, 0xffffffffffffffc1, F_ZNCV, 0, F_Z | F_C
    testl_rri addl.f, r0, r1, 0xffffffff, 0xffffffff00000001, F_ZNCV, 0, \
             F_Z | F_C
    testl_rri addl.f, r0, r1, -1, 0x8000000000000000, F_ZNCV, \
             0x7fffffffffffffff, F_C | F_V
    testl_rir addl.f, r0, 0xffffffff, r2, 0xffffffff00000001, F_ZNCV, 0, \
             F_Z | F_C

    /* addl.f with all flags clear */
    testl_rrr addl.f, r0, r1, r2, 0, 0, 0, 0, F_Z
    testl_rrr addl.f, r0, r1, r2, 0x100000000, 0x200000000, 0, 0x300000000, 0
    testl_rrr addl.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, 0, F_Z | F_C
    testl_rrr addl.f, r0, r1, r2, 0xfffffffffffffffe, 0xffffffffffffffff, 0, \
             0xfffffffffffffffd, F_N | F_C

    /* addl.cc: the destination is not changed if the condition is false */
    testl_rri addl.eq, r0, r0, 7, 0x100000005, F_Z, 0x10000000c, F_Z
    testl_rri addl.eq, r0, r0, 7, 0x100000005, 0, 0x100000005, 0
    testl_rri addl.ne, r0, r0, 1, 0xffffffff, 0, 0x100000000, 0
    testl_rri addl.ne, r0, r0, 1, 0xffffffff, F_Z, 0xffffffff, F_Z
    testl_rrr addl.mi, r0, r0, r2, 0x7fffffff, 0x100000000, F_N, 0x17fffffff, \
             F_N
    testl_rrr addl.pl, r0, r0, r2, 0x7fffffff, 0x100000000, F_N, 0x7fffffff, \
             F_N
    testl_rri addl.cs, r0, r0, 0xffffffff, 0x100000000, F_C, 0x1ffffffff, F_C
    testl_rri addl.cs, r0, r0, 0xffffffff, 0x100000000, 0, 0x100000000, 0
    testl_rri addl.cc, r0, r0, 5, 0x100000000, 0, 0x100000005, 0
    testl_rri addl.vs, r0, r0, 8, 0xffffffff00000007, F_V, \
             0xffffffff0000000f, F_V
    testl_rri addl.vc, r0, r0, 8, 0xffffffff00000007, F_V, \
             0xffffffff00000007, F_V
    testl_rrr addl.gt, r0, r0, r2, 0x100000000, 0x100000000, F_N, \
             0x100000000, F_N
    testl_rrr addl.lt, r0, r0, r2, 0x100000000, 0x100000000, F_N | F_V, \
             0x100000000, F_N | F_V
    testl_rrr addl.hi, r0, r0, r2, 0x100000000, 0x100000000, F_C, \
             0x100000000, F_C
    testl_rrr addl.ls, r0, r0, r2, 0x100000000, 0x100000000, F_Z, \
             0x200000000, F_Z

    /* addl.cc.f: the flags are not changed if the condition is false */
    testl_rri addl.eq.f, r0, r0, 1, 0xffffffffffffffff, F_Z, 0, F_Z | F_C
    testl_rri addl.eq.f, r0, r0, 1, 0xffffffffffffffff, F_N | F_C | F_V, \
             0xffffffffffffffff, F_N | F_C | F_V
    testl_rri addl.ne.f, r0, r0, 1, 0x7fffffffffffffff, 0, \
             0x8000000000000000, F_N | F_V
    testl_rri addl.ne.f, r0, r0, 1, 0x7fffffffffffffff, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV

    /* adcl a, b, c: a = b + c + C */
    testl_rrr adcl, r0, r1, r2, 5, 7, 0, 12, 0
    testl_rrr adcl, r0, r1, r2, 5, 7, F_C, 13, F_C
    testl_rrr adcl, r0, r1, r2, 0xffffffff, 0, F_C, 0x100000000, F_C
    testl_rrr adcl, r0, r1, r2, 0x7fffffffffffffff, 0, F_C, \
             0x8000000000000000, F_C
    testl_rrr adcl, r1, r1, r2, 0x123456789abcdef0, 0x1111111122222222, F_C, \
             0x23456789bcdf0113, F_C
    testl_rrr adcl, r1, r1, r1, 0x8000000080000000, 0x8000000080000000, F_C, \
             0x100000001, F_C
    testl_rri adcl, r0, r1, 63, 0xfffffffffffffffe, F_C, 62, F_C
    testl_rri adcl, r0, r1, 1, 0xffffffff, F_C, 0x100000001, F_C
    testl_rri adcl, r1, r1, -100, 0x100000000, F_C, 0xffffff9d, F_C
    testl_rri adcl, r0, r1, 0x12345678, 0x1000000000, F_C, 0x1012345679, F_C
    testl_rri adcl, r0, r1, -1, 0x100000000, F_C, 0x100000000, F_C
    testl_rir adcl, r0, 0xffffffff, r2, 0xffffffff, F_C, 0x1ffffffff, F_C

    /* adcl.f: the carry in changes the flags */
    testl_rrr adcl.f, r0, r1, r2, 0xfffffffffffffffe, 0, F_ZNCV, \
             0xffffffffffffffff, F_N
    testl_rrr adcl.f, r0, r1, r2, 0xffffffffffffffff, 0, F_ZNCV, 0, F_Z | F_C
    testl_rrr adcl.f, r0, r1, r2, 0xffffffff, 0, F_ZNCV, 0x100000000, 0
    testl_rrr adcl.f, r0, r1, r2, 0x7fffffffffffffff, 0, F_ZNCV, \
             0x8000000000000000, F_N | F_V
    testl_rrr adcl.f, r0, r1, r2, 0x7fffffffffffffff, 0, F_Z | F_N | F_V, \
             0x7fffffffffffffff, 0
    testl_rrr adcl.f, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, 1, F_C
    testl_rrr adcl.f, r0, r1, r2, 0xffffffffffffffff, 0xffffffffffffffff, \
             F_ZNCV, 0xffffffffffffffff, F_N | F_C
    testl_rrr adcl.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_Z | F_C
    testl_rrr adcl.f, r0, r1, r2, 0x8000000000000000, 0x8000000000000000, \
             F_Z | F_N | F_V, 0, F_Z | F_C | F_V
    testl_rrr adcl.f, r0, r1, r2, 0, 0, F_ZNCV, 1, 0
    testl_rrr adcl.f, r0, r1, r2, 0, 0, F_C, 1, 0
    testl_rrr adcl.f, r0, r1, r2, 1, 2, 0, 3, 0
    testl_rri adcl.f, r1, r1, -1, 0, F_C, 0, F_Z | F_C
    testl_rri adcl.f, r0, r1, 63, 0xffffffffffffffc1, F_C, 1, F_C
    testl_rri adcl.f, r0, r1, 0xffffffff, 0xffffffffffffffff, F_C, \
             0xffffffff, F_C
    testl_rir adcl.f, r0, 0xffffffff, r2, 0xffffffff00000000, F_C, 0, \
             F_Z | F_C

    /* adcl.cc: the condition cs and the carry in are the same flag */
    testl_rri adcl.cs, r0, r0, 1, 0xffffffff, F_C, 0x100000001, F_C
    testl_rri adcl.cs, r0, r0, 1, 0xffffffff, 0, 0xffffffff, 0
    testl_rri adcl.cc, r0, r0, 1, 0xffffffff, 0, 0x100000000, 0
    testl_rrr adcl.eq, r0, r0, r2, 0xffffffff, 0, F_Z | F_C, 0x100000000, \
             F_Z | F_C
    testl_rrr adcl.ne.f, r0, r0, r2, 0xffffffffffffffff, 0, F_N | F_C | F_V, \
             0, F_Z | F_C
    testl_rrr adcl.ne.f, r0, r0, r2, 0xffffffffffffffff, 0, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV

    /* add1l a, b, c: a = b + (c << 1) */
    testl_rrr add1l, r0, r1, r2, 1, 3, F_ZNCV, 7, F_ZNCV
    testl_rrr add1l, r0, r1, r2, 1, 0x80000000, F_ZNCV, 0x100000001, F_ZNCV
    testl_rrr add1l, r0, r1, r2, 0x100000000, 0xffffffff, F_ZNCV, \
             0x2fffffffe, F_ZNCV
    testl_rrr add1l, r0, r1, r2, 0x12345678, 0x7fffffffffffffff, F_ZNCV, \
             0x12345676, F_ZNCV
    testl_rrr add1l, r0, r1, r2, 5, 0x8000000000000000, F_ZNCV, 5, F_ZNCV
    testl_rrr add1l, r0, r1, r2, 5, 0xffffffffffffffff, F_ZNCV, 3, F_ZNCV
    testl_rrr add1l, r0, r1, r2, 0x8000000000000000, 0x4000000000000000, \
             F_ZNCV, 0, F_ZNCV
    testl_rrr add1l, r0, r1, r1, 0x4000000040000000, 0x4000000040000000, \
             F_ZNCV, 0xc0000000c0000000, F_ZNCV
    testl_rri add1l, r0, r1, 5, 100, F_ZNCV, 110, F_ZNCV
    testl_rri add1l, r0, r1, 63, 0xffffffff00000000, F_ZNCV, \
             0xffffffff0000007e, F_ZNCV
    testl_rri add1l, r1, r1, -100, 0x100000000, F_ZNCV, 0xffffff38, F_ZNCV
    testl_rri add1l, r0, r1, 0x80000000, 0x100000000, F_ZNCV, 0x200000000, \
             F_ZNCV
    testl_rri add1l, r0, r1, 0xffffffff, 0, F_ZNCV, 0x1fffffffe, F_ZNCV
    testl_rri add1l, r0, r1, -1, 0, F_ZNCV, 0xfffffffffffffffe, F_ZNCV
    testl_rir add1l, r0, 0x12345678, r2, 0x80000000, F_ZNCV, 0x112345678, \
             F_ZNCV
    testl_rrr add1l.f, r0, r1, r2, 0, 0x4000000000000000, F_ZNCV, \
             0x8000000000000000, F_N
    testl_rrr add1l.f, r0, r1, r2, 0, 0x8000000000000000, F_ZNCV, 0, F_Z
    testl_rrr add1l.f, r0, r1, r2, 0x7fffffffffffffff, 1, F_ZNCV, \
             0x8000000000000001, F_N | F_V
    testl_rrr add1l.f, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 1, F_C
    testl_rrr add1l.f, r0, r1, r2, 0x8000000000000000, 0x8000000000000000, \
             F_ZNCV, 0x8000000000000000, F_N
    testl_rrr add1l.f, r0, r1, r2, 0, 0x80000000, F_ZNCV, 0x100000000, 0
    testl_rrr add1l.f, r0, r1, r2, 0xffffffffffffffff, 0x8000000000000000, 0, \
             0xffffffffffffffff, F_N
    testl_rri add1l.eq, r0, r0, 5, 0x100000000, F_Z, 0x10000000a, F_Z
    testl_rri add1l.eq, r0, r0, 5, 0x100000000, 0, 0x100000000, 0

    /* add2l a, b, c: a = b + (c << 2) */
    testl_rrr add2l, r0, r1, r2, 1, 3, F_ZNCV, 13, F_ZNCV
    testl_rrr add2l, r0, r1, r2, 0, 0x40000000, F_ZNCV, 0x100000000, F_ZNCV
    testl_rrr add2l, r0, r1, r2, 0x12345678, 0x3fffffffffffffff, F_ZNCV, \
             0x12345674, F_ZNCV
    testl_rrr add2l, r0, r1, r2, 5, 0x4000000000000000, F_ZNCV, 5, F_ZNCV
    testl_rrr add2l, r0, r1, r2, 5, 0xffffffffffffffff, F_ZNCV, 1, F_ZNCV
    testl_rri add2l, r0, r1, 10, 200, F_ZNCV, 240, F_ZNCV
    testl_rri add2l, r0, r1, 63, 0xfffffffffffffff0, F_ZNCV, 236, F_ZNCV
    testl_rri add2l, r1, r1, -1, 0x100000000, F_ZNCV, 0xfffffffc, F_ZNCV
    testl_rri add2l, r0, r1, 0x40000000, 0, F_ZNCV, 0x100000000, F_ZNCV
    testl_rri add2l, r0, r1, -1, 0, F_ZNCV, 0xfffffffffffffffc, F_ZNCV
    testl_rir add2l, r0, 0x12345678, r2, 0x40000000, F_ZNCV, 0x112345678, \
             F_ZNCV
    testl_rrr add2l.f, r0, r1, r2, 0, 0x2000000000000000, F_ZNCV, \
             0x8000000000000000, F_N
    testl_rrr add2l.f, r0, r1, r2, 0xc000000000000000, 0x1000000000000000, \
             F_ZNCV, 0, F_Z | F_C
    testl_rrr add2l.f, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 3, F_C
    testl_rrr add2l.f, r0, r1, r2, 0xffffffff, 0x40000000, F_ZNCV, \
             0x1ffffffff, 0
    testl_rrr add2l.f, r0, r1, r2, 0xffffffffffffffff, 0x4000000000000000, 0, \
             0xffffffffffffffff, F_N
    testl_rri add2l.eq, r0, r0, 1, 1, F_Z, 5, F_Z
    testl_rri add2l.eq, r0, r0, 1, 1, 0, 1, 0

    /* add3l a, b, c: a = b + (c << 3) */
    testl_rrr add3l, r0, r1, r2, 1, 3, F_ZNCV, 25, F_ZNCV
    testl_rrr add3l, r0, r1, r2, 0, 0x10000000, F_ZNCV, 0x80000000, F_ZNCV
    testl_rrr add3l, r0, r1, r2, 0x12345678, 0x1fffffffffffffff, F_ZNCV, \
             0x12345670, F_ZNCV
    testl_rrr add3l, r0, r1, r2, 5, 0x2000000000000000, F_ZNCV, 5, F_ZNCV
    testl_rrr add3l, r0, r1, r2, 5, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffd, F_ZNCV
    testl_rri add3l, r0, r1, 7, 4, F_ZNCV, 60, F_ZNCV
    testl_rri add3l, r0, r1, 63, 0xfffffffffffffe00, F_ZNCV, \
             0xfffffffffffffff8, F_ZNCV
    testl_rri add3l, r1, r1, -1, 0x100000000, F_ZNCV, 0xfffffff8, F_ZNCV
    testl_rri add3l, r0, r1, 0x10000000, 0, F_ZNCV, 0x80000000, F_ZNCV
    testl_rri add3l, r0, r1, -1, 0, F_ZNCV, 0xfffffffffffffff8, F_ZNCV
    testl_rir add3l, r0, 0x12345678, r2, 0x10000000, F_ZNCV, 0x92345678, \
             F_ZNCV
    testl_rrr add3l.f, r0, r1, r2, 0, 0x1000000000000000, F_ZNCV, \
             0x8000000000000000, F_N
    testl_rrr add3l.f, r0, r1, r2, 0x8000000000000000, 0x1000000000000000, \
             F_ZNCV, 0, F_Z | F_C | F_V
    testl_rrr add3l.f, r0, r1, r2, 0xfffffffffffffff8, 1, F_ZNCV, 0, \
             F_Z | F_C
    testl_rrr add3l.f, r0, r1, r2, 0xfffffffffffffff8, 0x2000000000000001, 0, \
             0, F_Z | F_C
    testl_rri add3l.cs, r0, r0, 1, 0x100000000, F_C, 0x100000008, F_C
    testl_rri add3l.cs, r0, r0, 1, 0x100000000, 0, 0x100000000, 0

    /* addl_s b, b, c */
    testl_rrr addl_s, r1, r1, r2, 5, 7, F_ZNCV, 12, F_ZNCV
    testl_rrr addl_s, r1, r1, r2, 0xffffffff, 1, F_ZNCV, 0x100000000, F_ZNCV
    testl_rrr addl_s, r1, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 0, F_ZNCV
    testl_rrr addl_s, r12, r12, r13, 0x100000000, 0xffffffff, F_ZNCV, \
             0x1ffffffff, F_ZNCV
    testl_rrr addl_s, r1, r1, r1, 0x8000000080000000, 0x8000000080000000, \
             F_ZNCV, 0x100000000, F_ZNCV

    /* addl_s h, h, limm: the limm is below 0x80000000, see the notes */
    testl_rri addl_s, r1, r1, 0x12345678, 0x100000000, F_ZNCV, 0x112345678, \
             F_ZNCV
    testl_rri addl_s, r5, r5, 0x7fffffff, 0xffffffff, F_ZNCV, 0x17ffffffe, \
             F_ZNCV
    testl_rri addl_s, r14, r14, 0x7fffffff, 0xffffffff80000000, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
#ifndef ARC_NSIM
    /*
     * addl_s h, h, limm: the limm is sign-extended according to PRM.
     * nSIM zero-extends it, so these checks fail on nSIM and are not
     * built when ARC_NSIM is defined.
     */
    testl_rri addl_s, r5, r5, 0xffffffff, 0x100000005, F_ZNCV, \
             0x100000004, F_ZNCV
    testl_rri addl_s, r1, r1, 0x80000000, 0x200000000, F_ZNCV, \
             0x180000000, F_ZNCV
#endif

    /* addl_s b, sp, u7 */
    testl_rri addl_s, r1, sp, 0, 0x10000, F_ZNCV, 0x10000, F_ZNCV
    testl_rri addl_s, r1, sp, 4, 0xfffffffc, F_ZNCV, 0x100000000, F_ZNCV
    testl_rri addl_s, r12, sp, 64, 0x1ffffffc0, F_ZNCV, 0x200000000, F_ZNCV

    /* addl_s sp, sp, u9 */
    testl_rri addl_s, sp, sp, 8, 0x10000, F_ZNCV, 0x10008, F_ZNCV
    testl_rri addl_s, sp, sp, 508, 0x1ffffff00, F_ZNCV, 0x2000000fc, F_ZNCV
    testl_rri addl_s, sp, sp, 256, 0xffffffffffffff00, F_ZNCV, 0, F_ZNCV

    /* addl_s r0, gp, s11 */
    testl_rri addl_s, r0, gp, 0, 0x20000, F_ZNCV, 0x20000, F_ZNCV
    testl_rri addl_s, r0, gp, -4, 0x100000000, F_ZNCV, 0xfffffffc, F_ZNCV
    testl_rri addl_s, r0, gp, 1020, 0xfffffffffffffc04, F_ZNCV, 0, F_ZNCV
    testl_rri addl_s, r0, gp, -1024, 0x400, F_ZNCV, 0, F_ZNCV

    test_end
