/*
 * BCLRL: a = b & ~(1 << (c & 63))
 */

#include "macros64.inc"

    test_begin

    /* bclrl a, b, c */
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000001, \
             F_ZNCV, 0xfffffffffffffffd, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000001f, \
             F_ZNCV, 0xffffffff7fffffff, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000020, \
             F_ZNCV, 0xfffffffeffffffff, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000021, \
             F_ZNCV, 0xfffffffdffffffff, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003e, \
             F_ZNCV, 0xbfffffffffffffff, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003f, \
             F_ZNCV, 0x7fffffffffffffff, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000040, \
             F_ZNCV, 0xfffffffffffffffe, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000041, \
             F_ZNCV, 0xfffffffffffffffd, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000007f, \
             F_ZNCV, 0x7fffffffffffffff, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0x0000000100000020, \
             F_ZNCV, 0xfffffffeffffffff, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0xffffffffffffffff, 0xffffffffffffffc5, \
             F_ZNCV, 0xffffffffffffffdf, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0x0123456789abcdef, 0x8000000000000028, \
             F_ZNCV, 0x0123446789abcdef, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0x0000000100000000, 0x000000000000001f, \
             F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_rrr bclrl, r0, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr bclrl, r1, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rrr bclrl, r2, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rrr bclrl, r1, r1, r1, 0x2000000000000021, 0x2000000000000021, \
             F_ZNCV, 0x2000000000000021, F_ZNCV
    testl_rrr bclrl, r13, r14, r15, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV

    /* bclrl a, b, u6 */
    testl_rri bclrl, r0, r1, 0, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rri bclrl, r0, r1, 5, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffdf, F_ZNCV
    testl_rri bclrl, r0, r1, 32, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffeffffffff, F_ZNCV
    testl_rri bclrl, r0, r1, 47, 0xffffffffffffffff, F_ZNCV, \
             0xffff7fffffffffff, F_ZNCV
    testl_rri bclrl, r0, r1, 63, 0xffffffffffffffff, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV
    testl_rri bclrl, r0, r1, 32, 0x8000000100000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV

    /* bclrl b, b, s12 */
    testl_rri bclrl, r1, r1, 64, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rri bclrl, r1, r1, 100, 0xffffffffffffffff, F_ZNCV, \
             0xffffffefffffffff, F_ZNCV
    testl_rri bclrl, r1, r1, -1, 0xffffffffffffffff, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV
    testl_rri bclrl, r1, r1, 2047, 0xffffffffffffffff, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV
    testl_rri bclrl, r1, r1, -2048, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rri bclrl, r1, r1, -2047, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffd, F_ZNCV

    /* bclrl a, b, limm and bclrl a, limm, c */

    /* only the lower 6 bits of limm are used */
    testl_rri bclrl, r0, r1, 0x12345678, 0xffffffffffffffff, F_ZNCV, \
             0xfeffffffffffffff, F_ZNCV
    testl_rri bclrl, r0, r1, -305419896, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffeff, F_ZNCV
    testl_rri bclrl, r0, r1, 0xcafebabe, 0xffffffffffffffff, F_ZNCV, \
             0xbfffffffffffffff, F_ZNCV
    testl_rri bclrl, r0, r1, 0x80000000, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rri bclrl, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV
    testl_rri bclrl, r0, r1, 0x64, 0xffffffffffffffff, F_ZNCV, \
             0xffffffefffffffff, F_ZNCV
    testl_rir bclrl, r0, 0xcafebabe, r2, 0x0, F_ZNCV, 0xcafebabe, F_ZNCV
    testl_rir bclrl, r0, 0x12345678, r2, 0x5, F_ZNCV, 0x12345658, F_ZNCV
    testl_rir bclrl, r0, 0xcafebabe, r2, 0x1f, F_ZNCV, 0x4afebabe, F_ZNCV

    /* bclrl.f */
    testl_rrr bclrl.f, r0, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bclrl.f, r0, r1, r2, 0x1, 0x0, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bclrl.f, r0, r1, r2, 0x8000000000000000, 0x000000000000003f, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bclrl.f, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003f, \
             F_ZNCV, 0x7fffffffffffffff, F_C | F_V
    testl_rrr bclrl.f, r0, r1, r2, 0x8000000100000000, 0x0000000000000020, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr bclrl.f, r0, r1, r2, 0x80000000, 0x1f, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rrr bclrl.f, r0, r1, r2, 0x80000000, 0x3f, F_ZNCV, \
             0x80000000, F_C | F_V
    testl_rrr bclrl.f, r0, r1, r2, 0x8000000000000001, 0x0, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V
    testl_rrr bclrl.f, r0, r1, r2, 0x0000000100000000, 0x0000000000000040, 0, \
             0x0000000100000000, 0
    testl_rrr bclrl.f, r0, r1, r2, 0x8000000000000000, 0x000000000000007f, 0, \
             0x0, F_Z
    testl_rrr bclrl.f, r0, r1, r2, 0x8000000000000000, 0x0000000000000005, 0, \
             0x8000000000000000, F_N
    testl_rrr bclrl.f, r0, r1, r2, 0x0000000200000000, 0x0000000000000021, \
             F_C, 0x0, F_Z | F_C
    testl_rrr bclrl.f, r0, r1, r2, 0x0000000200000000, 0x0000000000000020, \
             F_V, 0x0000000200000000, F_V
    testl_rrr bclrl.f, r0, r1, r2, 0x0, 0x0, F_N, 0x0, F_Z
    testl_rri bclrl.f, r0, r1, 32, 0x0000000100000000, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rri bclrl.f, r0, r1, 63, 0xffffffff00000000, 0, 0x7fffffff00000000, 0
    testl_rri bclrl.f, r0, r1, 32, 0x8000000100000000, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V

    /* bclrl.cc b, b, c and bclrl.cc b, b, u6 and bclrl.cc b, b, limm */
    testl_rrr bclrl.eq, r0, r0, r2, 0xffffffffffffffff, 0x0000000000000020, \
             F_Z, 0xfffffffeffffffff, F_Z
    testl_rrr bclrl.eq, r0, r0, r2, 0xffffffffffffffff, 0x0000000000000020, 0, \
             0xffffffffffffffff, 0
    testl_rrr bclrl.ne, r0, r0, r2, 0xffffffffffffffff, 0x000000000000003f, 0, \
             0x7fffffffffffffff, 0
    testl_rrr bclrl.ne, r0, r0, r2, 0xffffffffffffffff, 0x000000000000003f, \
             F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rri bclrl.eq, r0, r0, 40, 0xffffffffffffffff, F_Z, \
             0xfffffeffffffffff, F_Z
    testl_rri bclrl.eq, r0, r0, 40, 0xffffffffffffffff, F_C, \
             0xffffffffffffffff, F_C
    testl_rri bclrl.cs, r0, r0, 33, 0xffffffffffffffff, F_C, \
             0xfffffffdffffffff, F_C
    testl_rri bclrl.cs, r0, r0, 33, 0xffffffffffffffff, F_N | F_V, \
             0xffffffffffffffff, F_N | F_V
    testl_rri bclrl.mi, r0, r0, 0x12345678, 0xffffffffffffffff, F_N, \
             0xfeffffffffffffff, F_N
    testl_rri bclrl.mi, r0, r0, 0x12345678, 0xffffffffffffffff, F_Z, \
             0xffffffffffffffff, F_Z
    testl_rri bclrl.pl, r0, r0, -305419896, 0xffffffffffffffff, 0, \
             0xfffffffffffffeff, 0
    testl_rri bclrl.pl, r0, r0, -305419896, 0xffffffffffffffff, F_N, \
             0xffffffffffffffff, F_N
    testl_rrr bclrl.vs, r0, r0, r2, 0xffffffffffffffff, 0x000000000000007f, \
             F_V, 0x7fffffffffffffff, F_V
    testl_rrr bclrl.vc, r0, r0, r2, 0xffffffffffffffff, 0x000000000000007f, \
             F_V, 0xffffffffffffffff, F_V

    test_end
