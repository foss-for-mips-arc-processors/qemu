/*
 * BICL: a = b & ~c
 */

#include "macros64.inc"

    test_begin

    /* bicl a, b, c */
    testl_rrr bicl, r0, r1, r2, 0xf0f0f0f0f0f0f0f0, 0xf0f0f0f0f0f0f0f0, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr bicl, r0, r1, r2, 0xffffffff00000000, 0xffffffff00000000, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr bicl, r0, r1, r2, 0x00000000ffffffff, 0xffffffff00000000, \
             F_ZNCV, 0x00000000ffffffff, F_ZNCV
    testl_rrr bicl, r0, r1, r2, 0xffffffffffffffff, 0xffffffff00000000, \
             F_ZNCV, 0x00000000ffffffff, F_ZNCV
    testl_rrr bicl, r0, r1, r2, 0xdeadbeefcafebabe, 0x0123456789abcdef, \
             F_ZNCV, 0xde8cba8842543210, F_ZNCV
    testl_rrr bicl, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rrr bicl, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 0x7fffffffffffffff, F_ZNCV
    testl_rrr bicl, r0, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rrr bicl, r0, r1, r1, 0xdeadbeefcafebabe, 0xdeadbeefcafebabe, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr bicl, r1, r1, r2, 0xdeadbeefcafebabe, 0x0123456789abcdef, \
             F_ZNCV, 0xde8cba8842543210, F_ZNCV
    testl_rrr bicl, r2, r1, r2, 0xdeadbeefcafebabe, 0x0123456789abcdef, \
             F_ZNCV, 0xde8cba8842543210, F_ZNCV
    testl_rrr bicl, r1, r1, r1, 0xdeadbeefcafebabe, 0xdeadbeefcafebabe, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr bicl, r13, r14, r15, 0xdeadbeefcafebabe, 0x0123456789abcdef, \
             F_ZNCV, 0xde8cba8842543210, F_ZNCV

    /* bicl a, b, u6 */
    testl_rri bicl, r0, r1, 63, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffc0, F_ZNCV
    testl_rri bicl, r0, r1, 5, 0x123456789abcdef7, F_ZNCV, \
             0x123456789abcdef2, F_ZNCV
    testl_rri bicl, r0, r1, 0, 0x0123456789abcdef, F_ZNCV, \
             0x0123456789abcdef, F_ZNCV
    testl_rri bicl, r0, r1, 1, 0x8000000000000001, F_ZNCV, \
             0x8000000000000000, F_ZNCV

    /* bicl b, b, s12: s12 is sign-extended to 64 bits */
    testl_rri bicl, r1, r1, -16, 0xffffffffffffffff, F_ZNCV, \
             0x000000000000000f, F_ZNCV
    testl_rri bicl, r1, r1, -1, 0x123456789abcdef0, F_ZNCV, 0x0, F_ZNCV
    testl_rri bicl, r1, r1, 100, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffff9b, F_ZNCV
    testl_rri bicl, r1, r1, 2047, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffff800, F_ZNCV
    testl_rri bicl, r1, r1, -2048, 0xffffffffffffffff, F_ZNCV, \
             0x00000000000007ff, F_ZNCV
    testl_rri bicl, r1, r1, 255, 0x0123456700000000, F_ZNCV, \
             0x0123456700000000, F_ZNCV

    /* bicl a, b, limm and bicl a, limm, c */

    /* limm is sign-extended for -0x80000000..0x7fffffff */
    testl_rri bicl, r0, r1, -305419896, 0xffffffffffffffff, F_ZNCV, \
             0x0000000012345677, F_ZNCV
    testl_rri bicl, r0, r1, 0x12345678, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffedcba987, F_ZNCV
    testl_rri bicl, r0, r1, -2049, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000800, F_ZNCV
    testl_rri bicl, r0, r1, 0x64, 0xffffffff, F_ZNCV, 0xffffff9b, F_ZNCV
    testl_rir bicl, r0, -305419896, r2, 0x00000000ffffffff, F_ZNCV, \
             0xffffffff00000000, F_ZNCV
    testl_rir bicl, r0, 0x12345678, r2, 0xffffffff00000000, F_ZNCV, \
             0x0000000012345678, F_ZNCV

    /* limm is zero-extended for 0x80000000..0xffffffff */
    testl_rri bicl, r0, r1, 0xcafebabe, 0xffffffffffffffff, F_ZNCV, \
             0xffffffff35014541, F_ZNCV
    testl_rri bicl, r0, r1, 0xcafebabe, 0xcafebabe, F_ZNCV, 0x0, F_ZNCV
    testl_rri bicl, r0, r1, 0x80000000, 0xffffffffffffffff, F_ZNCV, \
             0xffffffff7fffffff, F_ZNCV
    testl_rir bicl, r0, 0xcafebabe, r2, 0xffffffff00000000, F_ZNCV, \
             0x00000000cafebabe, F_ZNCV

    /* bicl.f */
    testl_rrr bicl.f, r0, r1, r2, 0xf0f0f0f0f0f0f0f0, 0xf0f0f0f0f0f0f0f0, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bicl.f, r0, r1, r2, 0xffffffff00000000, 0xffffffff00000000, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bicl.f, r0, r1, r2, 0x0000000100000000, 0x0000000100000000, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bicl.f, r0, r1, r2, 0xffffffff00000000, 0x00000000ffffffff, \
             F_ZNCV, 0xffffffff00000000, F_N | F_C | F_V
    testl_rrr bicl.f, r0, r1, r2, 0xffffffffffffffff, 0x7fffffffffffffff, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr bicl.f, r0, r1, r2, 0x80000000, 0x0, F_ZNCV, \
             0x80000000, F_C | F_V
    testl_rrr bicl.f, r0, r1, r2, 0xffffffff7fffffff, 0x8000000000000000, \
             F_ZNCV, 0x7fffffff7fffffff, F_C | F_V
    testl_rrr bicl.f, r0, r1, r2, 0xffffffffffffffff, 0x8000000000000000, 0, \
             0x7fffffffffffffff, 0
    testl_rrr bicl.f, r0, r1, r2, 0x0000000100000001, 0x0000000000000001, 0, \
             0x0000000100000000, 0
    testl_rrr bicl.f, r0, r1, r2, 0x1234567812345678, 0x0, F_C, \
             0x1234567812345678, F_C
    testl_rrr bicl.f, r0, r1, r2, 0x0000000100000001, 0x0000000100000001, F_V, \
             0x0, F_Z | F_V
    testl_rrr bicl.f, r0, r1, r2, 0xffffffff00000000, 0x00000000ffffffff, \
             F_Z | F_N, 0xffffffff00000000, F_N
    testl_rri bicl.f, r0, r1, 63, 0x3f, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rri bicl.f, r0, r1, 63, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffc0, F_N | F_C | F_V
    testl_rri bicl.f, r0, r1, 0, 0x0000000100000000, 0, 0x0000000100000000, 0
    testl_rri bicl.f, r1, r1, -1, 0xffffffffffffffff, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rri bicl.f, r1, r1, 100, 0xffffffffffffffff, 0, \
             0xffffffffffffff9b, F_N
    testl_rri bicl.f, r0, r1, 0xcafebabe, 0xcafebabe, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rri bicl.f, r0, r1, -305419896, 0xffffffffffffffff, 0, \
             0x0000000012345677, 0
    testl_rri bicl.f, r0, r1, 0x12345678, 0x8000000012345678, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V

    /* bicl.cc b, b, c and bicl.cc b, b, u6 and bicl.cc b, b, limm */
    testl_rrr bicl.eq, r0, r0, r2, 0xffffffff00000000, 0x0000ffff00000000, \
             F_Z, 0xffff000000000000, F_Z
    testl_rrr bicl.eq, r0, r0, r2, 0xffffffff00000000, 0x0000ffff00000000, 0, \
             0xffffffff00000000, 0
    testl_rrr bicl.ne, r0, r0, r2, 0xffffffff00000000, 0x0000ffff00000000, \
             F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_rrr bicl.ne, r0, r0, r2, 0xffffffff00000000, 0x0000ffff00000000, \
             F_N, 0xffff000000000000, F_N
    testl_rri bicl.eq, r0, r0, 48, 0x0123456700000030, F_Z, \
             0x0123456700000000, F_Z
    testl_rri bicl.eq, r0, r0, 48, 0x0123456700000030, F_C, \
             0x0123456700000030, F_C
    testl_rri bicl.cs, r0, r0, 48, 0x0123456700000030, F_C, \
             0x0123456700000000, F_C
    testl_rri bicl.mi, r0, r0, 0xcafebabe, 0x01234567ffffffff, F_N, \
             0x0123456735014541, F_N
    testl_rri bicl.mi, r0, r0, 0xcafebabe, 0x01234567ffffffff, F_Z, \
             0x01234567ffffffff, F_Z
    testl_rri bicl.pl, r0, r0, -305419896, 0xffffffffffffffff, 0, \
             0x0000000012345677, 0
    testl_rri bicl.pl, r0, r0, -305419896, 0xffffffffffffffff, F_N, \
             0xffffffffffffffff, F_N
    testl_rrr bicl.vs, r0, r0, r2, 0x1000000000000001, 0x0000000000000001, \
             F_V, 0x1000000000000000, F_V
    testl_rrr bicl.vc, r0, r0, r2, 0x1000000000000001, 0x0000000000000001, \
             F_Z | F_N | F_C, 0x1000000000000000, F_Z | F_N | F_C

    test_end
