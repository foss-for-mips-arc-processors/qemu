/*
 * MINL: a = min(b, c), signed 64-bit
 */

#include "macros64.inc"

    test_begin

    /* minl a, b, c */
    testl_rrr minl, r0, r1, r2, 5, 3, F_ZNCV, 3, F_ZNCV
    testl_rrr minl, r0, r1, r2, 3, 5, F_ZNCV, 3, F_ZNCV
    testl_rrr minl, r0, r1, r2, 7, 7, F_ZNCV, 7, F_ZNCV
    testl_rrr minl, r0, r1, r2, 0xffffffffffffffff, 0xfffffffffffffffe, \
             F_ZNCV, 0xfffffffffffffffe, F_ZNCV
    testl_rrr minl, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rrr minl, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rrr minl, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rrr minl, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rrr minl, r0, r1, r2, 0x8000000000000000, 0, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rrr minl, r0, r1, r2, 0, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rrr minl, r0, r1, r2, 0x200000000, 0x100000000, F_ZNCV, 0x100000000, \
             F_ZNCV
    testl_rrr minl, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0x100000000, \
             F_ZNCV
    testl_rrr minl, r0, r1, r2, 0xffffffff, 0x100000000, F_ZNCV, 0xffffffff, \
             F_ZNCV
    testl_rrr minl, r0, r1, r2, 0x100000000, 0xffffffff, F_ZNCV, 0xffffffff, \
             F_ZNCV
    testl_rrr minl, r0, r1, r2, 0x80000000, 0xffffffff80000000, F_ZNCV, \
             0xffffffff80000000, F_ZNCV
    testl_rrr minl, r0, r1, r2, 0xffffffff80000000, 0x80000000, F_ZNCV, \
             0xffffffff80000000, F_ZNCV
    testl_rrr minl, r0, r1, r2, 0x2deadbeef, 0x1deadbeef, F_ZNCV, 0x1deadbeef, \
             F_ZNCV
    testl_rrr minl, r0, r1, r2, 0xdeadbeef00000001, 0xdeadbeef00000002, \
             F_ZNCV, 0xdeadbeef00000001, F_ZNCV
    testl_rrr minl, r1, r1, r2, 5, 3, F_ZNCV, 3, F_ZNCV
    testl_rrr minl, r13, r14, r15, 3, 5, F_ZNCV, 3, F_ZNCV

    /* minl a, b, u6 */
    testl_rri minl, r0, r1, 5, 1, F_ZNCV, 1, F_ZNCV
    testl_rri minl, r0, r1, 5, 100, F_ZNCV, 5, F_ZNCV
    testl_rri minl, r0, r1, 63, 0, F_ZNCV, 0, F_ZNCV
    testl_rri minl, r0, r1, 63, 0x100000000, F_ZNCV, 63, F_ZNCV
    testl_rri minl, r0, r1, 1, 0xffffffffffffffff, F_ZNCV, 0xffffffffffffffff, \
             F_ZNCV
    testl_rri minl, r0, r1, 0, 0x8000000000000000, F_ZNCV, 0x8000000000000000, \
             F_ZNCV
    testl_rri minl, r0, r1, 63, 0x7fffffffffffffff, F_ZNCV, 63, F_ZNCV

    /* minl b, b, s12 */
    testl_rri minl, r1, r1, 1000, 100, F_ZNCV, 100, F_ZNCV
    testl_rri minl, r1, r1, -100, 5, F_ZNCV, 0xffffffffffffff9c, F_ZNCV
    testl_rri minl, r1, r1, -100, 0xffffffffffffff38, F_ZNCV, \
             0xffffffffffffff38, F_ZNCV
    testl_rri minl, r1, r1, -2048, 0, F_ZNCV, 0xfffffffffffff800, F_ZNCV
    testl_rri minl, r1, r1, -2048, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rri minl, r1, r1, 2047, 0x100000000, F_ZNCV, 2047, F_ZNCV
    testl_rri minl, r1, r1, -1, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV

    /* minl a, b, limm: from 0x80000000 up the limm is zero-extended */
    testl_rri minl, r0, r1, 0x80000000, 0, F_ZNCV, 0, F_ZNCV
    testl_rri minl, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rri minl, r0, r1, 0x12345678, 0x100000000, F_ZNCV, 0x12345678, \
             F_ZNCV
    testl_rri minl, r0, r1, 0x12345678, 0x10000000, F_ZNCV, 0x10000000, F_ZNCV
    testl_rri minl, r0, r1, 0x80000000, 0xffffffff80000000, F_ZNCV, \
             0xffffffff80000000, F_ZNCV
    testl_rri minl, r0, r1, 0x7fffffff, 0x7fffffffffffffff, F_ZNCV, \
             0x7fffffff, F_ZNCV

    /* minl a, b, limm: negative values are sign-extended */
    testl_rri minl, r0, r1, -0x80000000, 0, F_ZNCV, 0xffffffff80000000, F_ZNCV
    testl_rri minl, r0, r1, -100000, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rri minl, r0, r1, -100000, 0xfffffffffffe7960, F_ZNCV, \
             0xfffffffffffe7960, F_ZNCV
    testl_rri minl, r0, r1, -100000, 0xffffffffffff0000, F_ZNCV, \
             0xfffffffffffe7960, F_ZNCV

    /* minl a, limm, c */
    testl_rir minl, r0, 0x12345678, r2, 5, F_ZNCV, 5, F_ZNCV
    testl_rir minl, r0, 0x80000000, r2, 0, F_ZNCV, 0, F_ZNCV
    testl_rir minl, r0, 0x80000000, r2, 0xffffffff80000000, F_ZNCV, \
             0xffffffff80000000, F_ZNCV
    testl_rir minl, r0, -100000, r2, 0, F_ZNCV, 0xfffffffffffe7960, F_ZNCV
    testl_rir minl, r0, -0x80000000, r2, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rir minl, r0, 0xffffffff, r2, 0x100000000, F_ZNCV, 0xffffffff, \
             F_ZNCV
    testl_rir minl, r0, 0x12345678, r2, 0x112345678, F_ZNCV, 0x12345678, \
             F_ZNCV

    /* minl.f */
    testl_rrr minl.f, r0, r1, r2, 5, 3, F_ZNCV, 3, F_C
    testl_rrr minl.f, r0, r1, r2, 3, 5, F_ZNCV, 3, F_N
    testl_rrr minl.f, r0, r1, r2, 7, 7, F_ZNCV, 7, F_Z | F_C
    testl_rrr minl.f, r0, r1, r2, 0xffffffffffffffff, 0xfffffffffffffffe, \
             F_ZNCV, 0xfffffffffffffffe, F_C
    testl_rrr minl.f, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, \
             0xffffffffffffffff, F_N
    testl_rrr minl.f, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffff, F_C
    testl_rrr minl.f, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr minl.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0x8000000000000000, F_V
    testl_rrr minl.f, r0, r1, r2, 0x8000000000000000, 0, F_ZNCV, \
             0x8000000000000000, F_N
    testl_rrr minl.f, r0, r1, r2, 0, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V
    testl_rrr minl.f, r0, r1, r2, 0x200000000, 0x100000000, F_ZNCV, \
             0x100000000, F_C
    testl_rrr minl.f, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, \
             0x100000000, F_N
    testl_rrr minl.f, r0, r1, r2, 5, 5, 0, 5, F_Z | F_C
    testl_rrr minl.f, r0, r1, r2, 3, 5, 0, 3, F_N
    testl_rrr minl.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, 0, \
             0x8000000000000000, F_V
    testl_rrr minl.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, \
             0xffffffffffffffff, F_N
    testl_rri minl.f, r0, r1, 0x80000000, 0, F_ZNCV, 0, F_N
    testl_rri minl.f, r0, r1, -100000, 0x8000000000000000, 0, \
             0x8000000000000000, F_N
    testl_rir minl.f, r0, 0x80000000, r2, 0xffffffffffffffff, 0, \
             0xffffffffffffffff, F_C

    /* minl.cc b, b, c, minl.cc b, b, u6 and minl.cc b, b, limm */
    testl_rrr minl.eq, r1, r1, r2, 10, 1, F_Z | F_V, 1, F_Z | F_V
    testl_rrr minl.eq, r1, r1, r2, 10, 1, F_V, 10, F_V
    testl_rrr minl.ne, r1, r1, r2, 0x200000000, 0x100000000, 0, 0x100000000, 0
    testl_rrr minl.ne, r1, r1, r2, 0x200000000, 0x100000000, F_Z, 0x200000000, \
             F_Z
    testl_rrr minl.mi, r1, r1, r2, 3, 0xfffffffffffffffb, F_N, \
             0xfffffffffffffffb, F_N
    testl_rrr minl.mi, r1, r1, r2, 3, 0xfffffffffffffffb, 0, 3, 0
    testl_rri minl.cs, r1, r1, 5, 50, F_ZNCV, 5, F_ZNCV
    testl_rri minl.cs, r1, r1, 5, 50, F_Z | F_N | F_V, 50, F_Z | F_N | F_V
    testl_rri minl.gt, r1, r1, -100000, 0, 0, 0xfffffffffffe7960, 0
    testl_rri minl.gt, r1, r1, -100000, 0, F_Z | F_C, 0, F_Z | F_C
    testl_rrr minl.hi, r1, r1, r2, 0x100000000, 3, F_N | F_V, 3, F_N | F_V
    testl_rrr minl.hi, r1, r1, r2, 0x100000000, 3, F_Z | F_C, 0x100000000, \
             F_Z | F_C
    testl_rrr minl.lt.f, r1, r1, r2, 0x100000007, 7, F_N, 7, F_C
    testl_rrr minl.lt.f, r1, r1, r2, 0x100000007, 7, 0, 0x100000007, 0
    testl_rri minl.ge.f, r1, r1, 0x10000000, 0x12345678, F_Z | F_C, \
             0x10000000, F_C
    testl_rri minl.ge.f, r1, r1, 0x10000000, 0x12345678, F_N, 0x12345678, F_N

    test_end
