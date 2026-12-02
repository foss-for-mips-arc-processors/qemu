/*
 * ORL and ORL_S: a = b | c
 */

#include "macros64.inc"

    test_begin

    /* orl a, b, c */
    testl_rrr orl, r0, r1, r2, 0x0, 0x0, F_ZNCV, 0x0, F_ZNCV
    testl_rrr orl, r0, r1, r2, 0xf0f0f0f00f0f0f0f, 0x0f0f0f0ff0f0f0f0, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rrr orl, r0, r1, r2, 0xffffffff00000000, 0x00000000ffffffff, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rrr orl, r0, r1, r2, 0x0000000100000000, 0x0000000000000001, F_ZNCV, \
             0x0000000100000001, F_ZNCV
    testl_rrr orl, r0, r1, r2, 0xdeadbeef00000000, 0x00000000cafebabe, F_ZNCV, \
             0xdeadbeefcafebabe, F_ZNCV
    testl_rrr orl, r0, r1, r2, 0x0123456789abcdef, 0x8000000000000000, F_ZNCV, \
             0x8123456789abcdef, F_ZNCV
    testl_rrr orl, r0, r1, r2, 0x7fffffffffffffff, 0x0000000000000001, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV
    testl_rrr orl, r0, r1, r1, 0xdeadbeef00000000, 0xdeadbeef00000000, F_ZNCV, \
             0xdeadbeef00000000, F_ZNCV
    testl_rrr orl, r1, r1, r2, 0xdeadbeef00000000, 0x00000000cafebabe, F_ZNCV, \
             0xdeadbeefcafebabe, F_ZNCV
    testl_rrr orl, r2, r1, r2, 0xdeadbeef00000000, 0x00000000cafebabe, F_ZNCV, \
             0xdeadbeefcafebabe, F_ZNCV
    testl_rrr orl, r1, r1, r1, 0xdeadbeef00000000, 0xdeadbeef00000000, F_ZNCV, \
             0xdeadbeef00000000, F_ZNCV
    testl_rrr orl, r13, r14, r15, 0xdeadbeef00000000, 0x00000000cafebabe, \
             F_ZNCV, 0xdeadbeefcafebabe, F_ZNCV

    /* orl a, b, u6 */
    testl_rri orl, r0, r1, 63, 0xffffffff00000000, F_ZNCV, \
             0xffffffff0000003f, F_ZNCV
    testl_rri orl, r0, r1, 5, 0x123456789abcdef0, F_ZNCV, \
             0x123456789abcdef5, F_ZNCV
    testl_rri orl, r0, r1, 0, 0x0, F_ZNCV, 0x0, F_ZNCV
    testl_rri orl, r0, r1, 1, 0x8000000000000000, F_ZNCV, \
             0x8000000000000001, F_ZNCV

    /* orl b, b, s12: s12 is sign-extended to 64 bits */
    testl_rri orl, r1, r1, -16, 0x0000000100000000, F_ZNCV, \
             0xfffffffffffffff0, F_ZNCV
    testl_rri orl, r1, r1, -1, 0x123456789abcdef0, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rri orl, r1, r1, 100, 0xffffffff00000000, F_ZNCV, \
             0xffffffff00000064, F_ZNCV
    testl_rri orl, r1, r1, 2047, 0x8000000000000000, F_ZNCV, \
             0x80000000000007ff, F_ZNCV
    testl_rri orl, r1, r1, -2048, 0x0123456700000000, F_ZNCV, \
             0xfffffffffffff800, F_ZNCV
    testl_rri orl, r1, r1, 255, 0x0123456700000000, F_ZNCV, \
             0x01234567000000ff, F_ZNCV

    /* orl a, b, limm and orl a, limm, c */

    /* limm is sign-extended for -0x80000000..0x7fffffff */
    testl_rri orl, r0, r1, -305419896, 0x0, F_ZNCV, 0xffffffffedcba988, F_ZNCV
    testl_rri orl, r0, r1, 0x12345678, 0xffffffff00000000, F_ZNCV, \
             0xffffffff12345678, F_ZNCV
    testl_rri orl, r0, r1, -2049, 0x1234567800000000, F_ZNCV, \
             0xfffffffffffff7ff, F_ZNCV
    testl_rri orl, r0, r1, 0x64, 0x1000000000000000, F_ZNCV, \
             0x1000000000000064, F_ZNCV
    testl_rir orl, r0, -305419896, r2, 0x0, F_ZNCV, 0xffffffffedcba988, F_ZNCV
    testl_rir orl, r0, 0x12345678, r2, 0xffffffff00000000, F_ZNCV, \
             0xffffffff12345678, F_ZNCV

    /* limm is zero-extended for 0x80000000..0xffffffff */
    testl_rri orl, r0, r1, 0xcafebabe, 0xffffffff00000000, F_ZNCV, \
             0xffffffffcafebabe, F_ZNCV
    testl_rri orl, r0, r1, 0x80000000, 0x0123456700000000, F_ZNCV, \
             0x0123456780000000, F_ZNCV
    testl_rri orl, r0, r1, 0xffffffff, 0x8000000000000000, F_ZNCV, \
             0x80000000ffffffff, F_ZNCV
    testl_rir orl, r0, 0xcafebabe, r2, 0x0123456700000000, F_ZNCV, \
             0x01234567cafebabe, F_ZNCV

    /* orl.f */
    testl_rrr orl.f, r0, r1, r2, 0x0, 0x0, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr orl.f, r0, r1, r2, 0x0, 0x0, 0, 0x0, F_Z
    testl_rrr orl.f, r0, r1, r2, 0x0000000100000000, 0x0, F_ZNCV, \
             0x0000000100000000, F_C | F_V
    testl_rrr orl.f, r0, r1, r2, 0xffffffff, 0x0, F_ZNCV, 0xffffffff, F_C | F_V
    testl_rrr orl.f, r0, r1, r2, 0x8000000000000000, 0x0, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V
    testl_rrr orl.f, r0, r1, r2, 0x80000000, 0x0, F_ZNCV, 0x80000000, F_C | F_V
    testl_rrr orl.f, r0, r1, r2, 0x4000000000000000, 0x0000000000000001, \
             F_ZNCV, 0x4000000000000001, F_C | F_V
    testl_rrr orl.f, r0, r1, r2, 0x0000000100000000, 0x8000000000000000, 0, \
             0x8000000100000000, F_N
    testl_rrr orl.f, r0, r1, r2, 0x0000000000000001, 0x0000000100000000, F_C, \
             0x0000000100000001, F_C
    testl_rrr orl.f, r0, r1, r2, 0x0, 0x8000000000000000, F_V, \
             0x8000000000000000, F_N | F_V
    testl_rrr orl.f, r0, r1, r2, 0x0, 0x0, F_Z | F_N, 0x0, F_Z
    testl_rri orl.f, r0, r1, 0, 0x0, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rri orl.f, r0, r1, 63, 0x8000000000000000, F_ZNCV, \
             0x800000000000003f, F_N | F_C | F_V
    testl_rri orl.f, r0, r1, 1, 0x0000000100000000, 0, 0x0000000100000001, 0
    testl_rri orl.f, r1, r1, -1, 0x0, F_ZNCV, \
             0xffffffffffffffff, F_N | F_C | F_V
    testl_rri orl.f, r1, r1, 100, 0x0, 0, 0x64, 0
    testl_rri orl.f, r0, r1, 0xcafebabe, 0x0, F_ZNCV, 0xcafebabe, F_C | F_V
    testl_rri orl.f, r0, r1, -305419896, 0x0, 0, 0xffffffffedcba988, F_N
    testl_rri orl.f, r0, r1, 0x12345678, 0x0, F_ZNCV, 0x12345678, F_C | F_V

    /* orl.cc b, b, c and orl.cc b, b, u6 and orl.cc b, b, limm */
    testl_rrr orl.eq, r0, r0, r2, 0x0000000100000000, 0x00000000ffffffff, F_Z, \
             0x00000001ffffffff, F_Z
    testl_rrr orl.eq, r0, r0, r2, 0x0000000100000000, 0x00000000ffffffff, 0, \
             0x0000000100000000, 0
    testl_rrr orl.ne, r0, r0, r2, 0x0000000100000000, 0x00000000ffffffff, \
             F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_rrr orl.ne, r0, r0, r2, 0x0000000100000000, 0x00000000ffffffff, F_N, \
             0x00000001ffffffff, F_N
    testl_rri orl.eq, r0, r0, 48, 0x0123456700000000, F_Z, \
             0x0123456700000030, F_Z
    testl_rri orl.eq, r0, r0, 48, 0x0123456700000000, F_C, \
             0x0123456700000000, F_C
    testl_rri orl.cs, r0, r0, 48, 0x0123456700000000, F_C, \
             0x0123456700000030, F_C
    testl_rri orl.mi, r0, r0, 0xcafebabe, 0x0123456700000000, F_N, \
             0x01234567cafebabe, F_N
    testl_rri orl.mi, r0, r0, 0xcafebabe, 0x0123456700000000, F_Z, \
             0x0123456700000000, F_Z
    testl_rri orl.pl, r0, r0, -305419896, 0x0123456700000000, 0, \
             0xffffffffedcba988, 0
    testl_rri orl.pl, r0, r0, -305419896, 0x0123456700000000, F_N, \
             0x0123456700000000, F_N
    testl_rrr orl.vs, r0, r0, r2, 0x1000000000000000, 0x0000000000000001, F_V, \
             0x1000000000000001, F_V
    testl_rrr orl.vc, r0, r0, r2, 0x1000000000000000, 0x0000000000000001, F_V, \
             0x1000000000000000, F_V
    testl_rrr orl.vc, r0, r0, r2, 0x1000000000000000, 0x0000000000000001, \
             F_Z | F_N | F_C, 0x1000000000000001, F_Z | F_N | F_C

    /* orl_s b, b, c: flags are not changed */
    testl_rrr orl_s, r1, r1, r2, 0x1234567800000000, 0x00000000cafebabe, \
             F_ZNCV, 0x12345678cafebabe, F_ZNCV
    testl_rrr orl_s, r0, r0, r3, 0x0, 0x0, F_ZNCV, 0x0, F_ZNCV
    testl_rrr orl_s, r12, r12, r13, 0x8000000000000000, 0x0000000000000001, 0, \
             0x8000000000000001, 0
    testl_rrr orl_s, r14, r14, r15, 0x0000000100000000, 0x0000000100000002, \
             F_N, 0x0000000100000002, F_N
    testl_rrr orl_s, r2, r2, r2, 0xdeadbeefcafebabe, 0xdeadbeefcafebabe, \
             F_ZNCV, 0xdeadbeefcafebabe, F_ZNCV

    /* orl_s h, h, limm: limm is zero-extended */
    testl_rri orl_s, r0, r0, 0x12345678, 0xffffffff00000000, F_ZNCV, \
             0xffffffff12345678, F_ZNCV
    testl_rri orl_s, r5, r5, 0x5, 0x1234567800000000, F_ZNCV, \
             0x1234567800000005, F_ZNCV
    testl_rri orl_s, r20, r20, 0xfffffc18, 0x0123456789abcdef, 0, \
             0x01234567fffffdff, 0
    testl_rri orl_s, r13, r13, 0xcafebabe, 0x8000000000000000, F_ZNCV, \
             0x80000000cafebabe, F_ZNCV
    testl_rri orl_s, r3, r3, 0x80000000, 0x0, F_ZNCV, 0x80000000, F_ZNCV

    test_end
