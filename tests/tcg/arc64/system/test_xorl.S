/*
 * XORL: a = b ^ c
 */

#include "macros64.inc"

    test_begin

    /* xorl a, b, c */
    testl_rrr xorl, r0, r1, r2, 0xf0f0f0f0f0f0f0f0, 0xf0f0f0f0f0f0f0f0, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr xorl, r0, r1, r2, 0xffffffff00000000, 0x00000000ffffffff, \
             F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rrr xorl, r0, r1, r2, 0x0000000100000000, 0x0000000100000000, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr xorl, r0, r1, r2, 0x0000000100000001, 0x0000000100000000, \
             F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_rrr xorl, r0, r1, r2, 0xdeadbeefcafebabe, 0x0123456789abcdef, \
             F_ZNCV, 0xdf8efb8843557751, F_ZNCV
    testl_rrr xorl, r0, r1, r2, 0x8000000000000000, 0x0000000080000000, \
             F_ZNCV, 0x8000000080000000, F_ZNCV
    testl_rrr xorl, r0, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rrr xorl, r0, r1, r1, 0xdeadbeefcafebabe, 0xdeadbeefcafebabe, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr xorl, r1, r1, r2, 0xdeadbeefcafebabe, 0x0123456789abcdef, \
             F_ZNCV, 0xdf8efb8843557751, F_ZNCV
    testl_rrr xorl, r2, r1, r2, 0xdeadbeefcafebabe, 0x0123456789abcdef, \
             F_ZNCV, 0xdf8efb8843557751, F_ZNCV
    testl_rrr xorl, r1, r1, r1, 0xdeadbeefcafebabe, 0xdeadbeefcafebabe, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr xorl, r13, r14, r15, 0xdeadbeefcafebabe, 0x0123456789abcdef, \
             F_ZNCV, 0xdf8efb8843557751, F_ZNCV

    /* xorl a, b, u6 */
    testl_rri xorl, r0, r1, 63, 0xffffffff00000000, F_ZNCV, \
             0xffffffff0000003f, F_ZNCV
    testl_rri xorl, r0, r1, 5, 0x123456789abcdef0, F_ZNCV, \
             0x123456789abcdef5, F_ZNCV
    testl_rri xorl, r0, r1, 0, 0x0123456789abcdef, F_ZNCV, \
             0x0123456789abcdef, F_ZNCV
    testl_rri xorl, r0, r1, 1, 0x8000000000000001, F_ZNCV, \
             0x8000000000000000, F_ZNCV

    /* xorl b, b, s12: s12 is sign-extended to 64 bits */
    testl_rri xorl, r1, r1, -16, 0xffffffff00000000, F_ZNCV, \
             0x00000000fffffff0, F_ZNCV
    testl_rri xorl, r1, r1, -1, 0x123456789abcdef0, F_ZNCV, \
             0xedcba9876543210f, F_ZNCV
    testl_rri xorl, r1, r1, 100, 0xffffffff00000000, F_ZNCV, \
             0xffffffff00000064, F_ZNCV
    testl_rri xorl, r1, r1, 2047, 0x8000000000000000, F_ZNCV, \
             0x80000000000007ff, F_ZNCV
    testl_rri xorl, r1, r1, -2048, 0x00000000fffff800, F_ZNCV, \
             0xffffffff00000000, F_ZNCV
    testl_rri xorl, r1, r1, 255, 0x0123456700000000, F_ZNCV, \
             0x01234567000000ff, F_ZNCV

    /* xorl a, b, limm and xorl a, limm, c */

    /* limm is sign-extended for -0x80000000..0x7fffffff */
    testl_rri xorl, r0, r1, -305419896, 0xffffffffffffffff, F_ZNCV, \
             0x0000000012345677, F_ZNCV
    testl_rri xorl, r0, r1, 0x12345678, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffedcba987, F_ZNCV
    testl_rri xorl, r0, r1, -2049, 0x1234567800000000, F_ZNCV, \
             0xedcba987fffff7ff, F_ZNCV
    testl_rri xorl, r0, r1, 0x64, 0x1000000000000000, F_ZNCV, \
             0x1000000000000064, F_ZNCV
    testl_rir xorl, r0, -305419896, r2, 0xffffffffffffffff, F_ZNCV, \
             0x0000000012345677, F_ZNCV
    testl_rir xorl, r0, 0x12345678, r2, 0xffffffff, F_ZNCV, 0xedcba987, F_ZNCV

    /* limm is zero-extended for 0x80000000..0xffffffff */
    testl_rri xorl, r0, r1, 0xcafebabe, 0xffffffffffffffff, F_ZNCV, \
             0xffffffff35014541, F_ZNCV
    testl_rri xorl, r0, r1, 0xcafebabe, 0xcafebabe, F_ZNCV, 0x0, F_ZNCV
    testl_rri xorl, r0, r1, 0x80000000, 0x8000000080000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rir xorl, r0, 0xcafebabe, r2, 0xffffffffffffffff, F_ZNCV, \
             0xffffffff35014541, F_ZNCV

    /* xorl.f */
    testl_rrr xorl.f, r0, r1, r2, 0x0, 0x0, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr xorl.f, r0, r1, r2, 0xdeadbeefcafebabe, 0xdeadbeefcafebabe, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr xorl.f, r0, r1, r2, 0x0000000100000000, 0x0000000100000000, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr xorl.f, r0, r1, r2, 0x0000000100000000, 0x0, F_ZNCV, \
             0x0000000100000000, F_C | F_V
    testl_rrr xorl.f, r0, r1, r2, 0xffffffff, 0x0, F_ZNCV, \
             0xffffffff, F_C | F_V
    testl_rrr xorl.f, r0, r1, r2, 0x8000000000000000, 0x0, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V
    testl_rrr xorl.f, r0, r1, r2, 0x80000000, 0x0, F_ZNCV, \
             0x80000000, F_C | F_V
    testl_rrr xorl.f, r0, r1, r2, 0xffffffffffffffff, 0x7fffffffffffffff, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr xorl.f, r0, r1, r2, 0xdeadbeefcafebabe, 0xdeadbeefcafebabe, 0, \
             0x0, F_Z
    testl_rrr xorl.f, r0, r1, r2, 0x8000000000000001, 0x0000000000000001, 0, \
             0x8000000000000000, F_N
    testl_rrr xorl.f, r0, r1, r2, 0x0000000100000000, 0x0000000100000001, F_C, \
             0x0000000000000001, F_C
    testl_rrr xorl.f, r0, r1, r2, 0x8000000000000000, 0x0, F_V, \
             0x8000000000000000, F_N | F_V
    testl_rri xorl.f, r0, r1, 1, 0x1, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rri xorl.f, r0, r1, 63, 0x8000000000000000, F_ZNCV, \
             0x800000000000003f, F_N | F_C | F_V
    testl_rri xorl.f, r0, r1, 0, 0x0000000100000000, 0, 0x0000000100000000, 0
    testl_rri xorl.f, r1, r1, -1, 0xffffffffffffffff, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rri xorl.f, r1, r1, 100, 0x64, 0, 0x0, F_Z
    testl_rri xorl.f, r0, r1, 0xcafebabe, 0xcafebabe, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rri xorl.f, r0, r1, -305419896, 0xffffffff00000000, 0, \
             0x00000000edcba988, 0
    testl_rri xorl.f, r0, r1, 0x12345678, 0x12345678, F_ZNCV, \
             0x0, F_Z | F_C | F_V

    /* xorl.cc b, b, c and xorl.cc b, b, u6 and xorl.cc b, b, limm */
    testl_rrr xorl.eq, r0, r0, r2, 0x0000000100000000, 0x00000000ffffffff, \
             F_Z, 0x00000001ffffffff, F_Z
    testl_rrr xorl.eq, r0, r0, r2, 0x0000000100000000, 0x00000000ffffffff, 0, \
             0x0000000100000000, 0
    testl_rrr xorl.ne, r0, r0, r2, 0x0000000100000000, 0x00000000ffffffff, \
             F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_rrr xorl.ne, r0, r0, r2, 0x0000000100000000, 0x00000000ffffffff, \
             F_N, 0x00000001ffffffff, F_N
    testl_rri xorl.eq, r0, r0, 48, 0x0123456700000000, F_Z, \
             0x0123456700000030, F_Z
    testl_rri xorl.eq, r0, r0, 48, 0x0123456700000000, F_C, \
             0x0123456700000000, F_C
    testl_rri xorl.cs, r0, r0, 48, 0x0123456700000000, F_C, \
             0x0123456700000030, F_C
    testl_rri xorl.mi, r0, r0, 0xcafebabe, 0x0123456700000000, F_N, \
             0x01234567cafebabe, F_N
    testl_rri xorl.mi, r0, r0, 0xcafebabe, 0x0123456700000000, F_Z, \
             0x0123456700000000, F_Z
    testl_rri xorl.pl, r0, r0, -305419896, 0x0123456700000000, 0, \
             0xfedcba98edcba988, 0
    testl_rri xorl.pl, r0, r0, -305419896, 0x0123456700000000, F_N, \
             0x0123456700000000, F_N
    testl_rrr xorl.vs, r0, r0, r2, 0x1000000000000000, 0x0000000000000001, \
             F_V, 0x1000000000000001, F_V
    testl_rrr xorl.vc, r0, r0, r2, 0x1000000000000000, 0x0000000000000001, \
             F_Z | F_N | F_C, 0x1000000000000001, F_Z | F_N | F_C

    test_end
