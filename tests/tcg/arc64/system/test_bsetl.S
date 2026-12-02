/*
 * BSETL: a = b | (1 << (c & 63))
 */

#include "macros64.inc"

    test_begin

    /* bsetl a, b, c */
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x0, F_ZNCV, 0x1, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x1, F_ZNCV, 0x2, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x1f, F_ZNCV, 0x80000000, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x0000000000000020, F_ZNCV, \
             0x0000000100000000, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x0000000000000021, F_ZNCV, \
             0x0000000200000000, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x000000000000003e, F_ZNCV, \
             0x4000000000000000, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x000000000000003f, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x40, F_ZNCV, 0x1, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x41, F_ZNCV, 0x2, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x000000000000007f, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0x0000000100000020, F_ZNCV, \
             0x0000000100000000, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0, 0xffffffffffffffc5, F_ZNCV, \
             0x0000000000000020, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0123456789abcdef, 0x8000000000000028, \
             F_ZNCV, 0x0123456789abcdef, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0000000100000000, 0x000000000000001f, \
             F_ZNCV, 0x0000000180000000, F_ZNCV
    testl_rrr bsetl, r0, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_rrr bsetl, r1, r1, r2, 0x0, 0x0, F_ZNCV, 0x1, F_ZNCV
    testl_rrr bsetl, r2, r1, r2, 0x0, 0x0, F_ZNCV, 0x1, F_ZNCV
    testl_rrr bsetl, r1, r1, r1, 0x2000000000000021, 0x2000000000000021, \
             F_ZNCV, 0x2000000200000021, F_ZNCV
    testl_rrr bsetl, r13, r14, r15, 0x0, 0x0, F_ZNCV, 0x1, F_ZNCV

    /* bsetl a, b, u6 */
    testl_rri bsetl, r0, r1, 0, 0x0, F_ZNCV, 0x1, F_ZNCV
    testl_rri bsetl, r0, r1, 5, 0x1234567800000000, F_ZNCV, \
             0x1234567800000020, F_ZNCV
    testl_rri bsetl, r0, r1, 32, 0x0, F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_rri bsetl, r0, r1, 47, 0x0, F_ZNCV, 0x0000800000000000, F_ZNCV
    testl_rri bsetl, r0, r1, 63, 0x0, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rri bsetl, r0, r1, 32, 0x00000000ffffffff, F_ZNCV, \
             0x00000001ffffffff, F_ZNCV

    /* bsetl b, b, s12 */
    testl_rri bsetl, r1, r1, 64, 0x0, F_ZNCV, 0x1, F_ZNCV
    testl_rri bsetl, r1, r1, 100, 0x0, F_ZNCV, 0x0000001000000000, F_ZNCV
    testl_rri bsetl, r1, r1, -1, 0x0, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rri bsetl, r1, r1, 2047, 0x0, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rri bsetl, r1, r1, -2048, 0x0, F_ZNCV, 0x1, F_ZNCV
    testl_rri bsetl, r1, r1, -2047, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV

    /* bsetl a, b, limm and bsetl a, limm, c */

    /* only the lower 6 bits of limm are used */
    testl_rri bsetl, r0, r1, 0x12345678, 0x0, F_ZNCV, \
             0x0100000000000000, F_ZNCV
    testl_rri bsetl, r0, r1, -305419896, 0x0, F_ZNCV, 0x100, F_ZNCV
    testl_rri bsetl, r0, r1, 0xcafebabe, 0x0, F_ZNCV, \
             0x4000000000000000, F_ZNCV
    testl_rri bsetl, r0, r1, 0x80000000, 0x0, F_ZNCV, 0x1, F_ZNCV
    testl_rri bsetl, r0, r1, 0xffffffff, 0x0, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rri bsetl, r0, r1, 0x64, 0x0, F_ZNCV, 0x0000001000000000, F_ZNCV
    testl_rir bsetl, r0, 0xcafebabe, r2, 0x0, F_ZNCV, 0xcafebabf, F_ZNCV
    testl_rir bsetl, r0, 0x12345678, r2, 0x5, F_ZNCV, 0x12345678, F_ZNCV
    testl_rir bsetl, r0, 0xcafebabe, r2, 0x000000000000003f, F_ZNCV, \
             0x80000000cafebabe, F_ZNCV

    /* bsetl.f */
    testl_rrr bsetl.f, r0, r1, r2, 0x0, 0x000000000000003f, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V
    testl_rrr bsetl.f, r0, r1, r2, 0x0, 0x0000000000000020, F_ZNCV, \
             0x0000000100000000, F_C | F_V
    testl_rrr bsetl.f, r0, r1, r2, 0x0, 0x1f, F_ZNCV, 0x80000000, F_C | F_V
    testl_rrr bsetl.f, r0, r1, r2, 0x0, 0x0, F_ZNCV, 0x1, F_C | F_V
    testl_rrr bsetl.f, r0, r1, r2, 0x7fffffffffffffff, 0x000000000000003f, \
             F_ZNCV, 0xffffffffffffffff, F_N | F_C | F_V
    testl_rrr bsetl.f, r0, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_ZNCV, 0x0000000100000000, F_C | F_V
    testl_rrr bsetl.f, r0, r1, r2, 0x8000000000000000, 0x0000000000000005, \
             F_ZNCV, 0x8000000000000020, F_N | F_C | F_V
    testl_rrr bsetl.f, r0, r1, r2, 0x0000000100000000, 0x0000000000000040, 0, \
             0x0000000100000001, 0
    testl_rrr bsetl.f, r0, r1, r2, 0x0, 0x000000000000007f, 0, \
             0x8000000000000000, F_N
    testl_rrr bsetl.f, r0, r1, r2, 0x00000000ffffffff, 0x0000000000000020, \
             F_C, 0x00000001ffffffff, F_C
    testl_rrr bsetl.f, r0, r1, r2, 0x0, 0x0000000000000028, F_V, \
             0x0000010000000000, F_V
    testl_rrr bsetl.f, r0, r1, r2, 0x0, 0x0, F_Z | F_N, 0x1, 0
    testl_rri bsetl.f, r0, r1, 32, 0x0, F_ZNCV, 0x0000000100000000, F_C | F_V
    testl_rri bsetl.f, r0, r1, 63, 0x0, 0, 0x8000000000000000, F_N
    testl_rri bsetl.f, r0, r1, 31, 0xffffffff, F_ZNCV, 0xffffffff, F_C | F_V

    /* bsetl.cc b, b, c and bsetl.cc b, b, u6 and bsetl.cc b, b, limm */
    testl_rrr bsetl.eq, r0, r0, r2, 0x0, 0x0000000000000020, F_Z, \
             0x0000000100000000, F_Z
    testl_rrr bsetl.eq, r0, r0, r2, 0x0, 0x20, 0, 0x0, 0
    testl_rrr bsetl.ne, r0, r0, r2, 0x0, 0x000000000000003f, 0, \
             0x8000000000000000, 0
    testl_rrr bsetl.ne, r0, r0, r2, 0x0, 0x3f, F_ZNCV, 0x0, F_ZNCV
    testl_rri bsetl.eq, r0, r0, 40, 0x0, F_Z, 0x0000010000000000, F_Z
    testl_rri bsetl.eq, r0, r0, 40, 0x0, F_C, 0x0, F_C
    testl_rri bsetl.cs, r0, r0, 33, 0x00000000ffffffff, F_C, \
             0x00000002ffffffff, F_C
    testl_rri bsetl.cs, r0, r0, 33, 0xffffffff, F_N | F_V, \
             0xffffffff, F_N | F_V
    testl_rri bsetl.mi, r0, r0, 0x12345678, 0x0, F_N, 0x0100000000000000, F_N
    testl_rri bsetl.mi, r0, r0, 0x12345678, 0x0, F_Z, 0x0, F_Z
    testl_rri bsetl.pl, r0, r0, -305419896, 0x0, 0, 0x100, 0
    testl_rri bsetl.pl, r0, r0, -305419896, 0x0, F_N, 0x0, F_N
    testl_rrr bsetl.vs, r0, r0, r2, 0x0, 0x000000000000007f, F_V, \
             0x8000000000000000, F_V
    testl_rrr bsetl.vc, r0, r0, r2, 0x0, 0x7f, F_V, 0x0, F_V

    test_end
