/*
 * BMSKNL: a = b & ~((2 << (c & 63)) - 1)
 */

#include "macros64.inc"

    test_begin

    /* bmsknl a, b, c */
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000001, \
             F_ZNCV, 0xfffffffffffffffc, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000007, \
             F_ZNCV, 0xffffffffffffff00, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000001e, \
             F_ZNCV, 0xffffffff80000000, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000001f, \
             F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000020, \
             F_ZNCV, 0xfffffffe00000000, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000021, \
             F_ZNCV, 0xfffffffc00000000, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000027, \
             F_ZNCV, 0xffffff0000000000, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003e, \
             F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003f, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000040, \
             F_ZNCV, 0xfffffffffffffffe, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000041, \
             F_ZNCV, 0xfffffffffffffffc, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000007f, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0x000000010000000f, \
             F_ZNCV, 0xffffffffffff0000, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xffffffffffffffff, 0xffffffffffffffe3, \
             F_ZNCV, 0xfffffff000000000, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0x123456789abcdef0, 0x8000000000000027, \
             F_ZNCV, 0x1234560000000000, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0xcafebabedeadbeef, 0x000000000000003f, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr bmsknl, r0, r1, r2, 0x8000000000000000, 0x000000000000003e, \
             F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rrr bmsknl, r1, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rrr bmsknl, r2, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rrr bmsknl, r1, r1, r1, 0x2000000000000021, 0x2000000000000021, \
             F_ZNCV, 0x2000000000000000, F_ZNCV
    testl_rrr bmsknl, r13, r14, r15, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV

    /* bmsknl a, b, u6 */
    testl_rri bmsknl, r0, r1, 0, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rri bmsknl, r0, r1, 15, 0x123456789abcdef0, F_ZNCV, \
             0x123456789abc0000, F_ZNCV
    testl_rri bmsknl, r0, r1, 31, 0xffffffffffffffff, F_ZNCV, \
             0xffffffff00000000, F_ZNCV
    testl_rri bmsknl, r0, r1, 32, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffe00000000, F_ZNCV
    testl_rri bmsknl, r0, r1, 47, 0xcafebabedeadbeef, F_ZNCV, \
             0xcafe000000000000, F_ZNCV
    testl_rri bmsknl, r0, r1, 63, 0x8000000000000000, F_ZNCV, 0x0, F_ZNCV
    testl_rri bmsknl, r0, r1, 62, 0xffffffffffffffff, F_ZNCV, \
             0x8000000000000000, F_ZNCV

    /* bmsknl b, b, s12 */
    testl_rri bmsknl, r1, r1, 64, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rri bmsknl, r1, r1, 100, 0x123456789abcdef0, F_ZNCV, \
             0x1234566000000000, F_ZNCV
    testl_rri bmsknl, r1, r1, -1, 0xffffffffffffffff, F_ZNCV, 0x0, F_ZNCV
    testl_rri bmsknl, r1, r1, 2047, 0xffffffffffffffff, F_ZNCV, 0x0, F_ZNCV
    testl_rri bmsknl, r1, r1, -2048, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rri bmsknl, r1, r1, -2047, 0xcafebabedeadbeef, F_ZNCV, \
             0xcafebabedeadbeec, F_ZNCV

    /* bmsknl a, b, limm and bmsknl a, limm, c */

    /* only the lower 6 bits of limm are used */
    testl_rri bmsknl, r0, r1, 0x12345678, 0xffffffffffffffff, F_ZNCV, \
             0xfe00000000000000, F_ZNCV
    testl_rri bmsknl, r0, r1, -305419896, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffe00, F_ZNCV
    testl_rri bmsknl, r0, r1, 0xcafebabe, 0xffffffffffffffff, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rri bmsknl, r0, r1, 0x80000000, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rri bmsknl, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, \
             0x0, F_ZNCV
    testl_rri bmsknl, r0, r1, 0x64, 0xffffffffffffffff, F_ZNCV, \
             0xffffffe000000000, F_ZNCV
    testl_rir bmsknl, r0, 0xcafebabe, r2, 0x0, F_ZNCV, 0xcafebabe, F_ZNCV
    testl_rir bmsknl, r0, 0x12345678, r2, 0x3f, F_ZNCV, 0x0, F_ZNCV
    testl_rir bmsknl, r0, 0xcafebabe, r2, 0x1f, F_ZNCV, 0x0, F_ZNCV

    /* bmsknl.f */
    testl_rrr bmsknl.f, r0, r1, r2, 0xffffffff, 0x1f, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0x0123456789abcdef, 0x000000000000001f, \
             F_ZNCV, 0x0123456700000000, F_C | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0x0123456789abcdef, 0x0000000000000020, \
             F_ZNCV, 0x0123456600000000, F_C | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003e, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0x8000000000000000, 0x000000000000003f, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0xfedcba9876543210, 0x0000000000000037, \
             F_ZNCV, 0xfe00000000000000, F_N | F_C | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003f, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0x0000000100000000, 0x000000000000001f, \
             F_ZNCV, 0x0000000100000000, F_C | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0xffffffff00000000, 0x000000000000001f, 0, \
             0xffffffff00000000, F_N
    testl_rrr bmsknl.f, r0, r1, r2, 0xffffffff00000000, 0x0000000000000020, 0, \
             0xfffffffe00000000, F_N
    testl_rrr bmsknl.f, r0, r1, r2, 0xffffffffffffffff, 0x000000000000007f, 0, \
             0x0, F_Z
    testl_rrr bmsknl.f, r0, r1, r2, 0x8000000000000001, 0x0, 0, \
             0x8000000000000000, F_N
    testl_rrr bmsknl.f, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003e, \
             F_C, 0x8000000000000000, F_N | F_C
    testl_rrr bmsknl.f, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003f, \
             F_V, 0x0, F_Z | F_V
    testl_rrr bmsknl.f, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000001, \
             F_Z | F_N, 0xfffffffffffffffc, F_N
    testl_rri bmsknl.f, r0, r1, 31, 0xffffffff, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rri bmsknl.f, r0, r1, 63, 0xffffffffffffffff, 0, 0x0, F_Z
    testl_rri bmsknl.f, r0, r1, 62, 0xffffffffffffffff, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V
    testl_rri bmsknl.f, r0, r1, 31, 0xffffffff80000000, F_ZNCV, \
             0xffffffff00000000, F_N | F_C | F_V

    /* bmsknl.cc b, b, c and bmsknl.cc b, b, u6 and bmsknl.cc b, b, limm */
    testl_rrr bmsknl.eq, r0, r0, r2, 0xffffffffffffffff, 0x0000000000000027, \
             F_Z, 0xffffff0000000000, F_Z
    testl_rrr bmsknl.eq, r0, r0, r2, 0xffffffffffffffff, 0x0000000000000027, \
             0, 0xffffffffffffffff, 0
    testl_rrr bmsknl.ne, r0, r0, r2, 0xcafebabedeadbeef, 0x0000000000000028, \
             0, 0xcafeba0000000000, 0
    testl_rrr bmsknl.ne, r0, r0, r2, 0xcafebabedeadbeef, 0x0000000000000028, \
             F_ZNCV, 0xcafebabedeadbeef, F_ZNCV
    testl_rri bmsknl.eq, r0, r0, 40, 0xffffffffffffffff, F_Z, \
             0xfffffe0000000000, F_Z
    testl_rri bmsknl.eq, r0, r0, 40, 0xffffffffffffffff, F_C, \
             0xffffffffffffffff, F_C
    testl_rri bmsknl.cs, r0, r0, 33, 0xffffffffffffffff, F_C, \
             0xfffffffc00000000, F_C
    testl_rri bmsknl.cs, r0, r0, 33, 0xffffffffffffffff, F_N | F_V, \
             0xffffffffffffffff, F_N | F_V
    testl_rri bmsknl.mi, r0, r0, 0x12345678, 0xffffffffffffffff, F_N, \
             0xfe00000000000000, F_N
    testl_rri bmsknl.mi, r0, r0, 0x12345678, 0xffffffffffffffff, F_Z, \
             0xffffffffffffffff, F_Z
    testl_rri bmsknl.pl, r0, r0, -305419896, 0xffffffffffffffff, 0, \
             0xfffffffffffffe00, 0
    testl_rri bmsknl.pl, r0, r0, -305419896, 0xffffffffffffffff, F_N, \
             0xffffffffffffffff, F_N
    testl_rrr bmsknl.vs, r0, r0, r2, 0xffffffffffffffff, 0x0000000000000005, \
             F_V, 0xffffffffffffffc0, F_V
    testl_rrr bmsknl.vc, r0, r0, r2, 0xffffffffffffffff, 0x0000000000000005, \
             F_V, 0xffffffffffffffff, F_V

    test_end
