/*
 * SWAPL: a = b with its 32-bit halves exchanged
 */

#include "macros64.inc"

    test_begin

    /* swapl b, c */
    testl_rr swapl, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr swapl, r0, r1, 0xffffffffffffffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr swapl, r0, r1, 0x1122334455667788, F_ZNCV, 0x5566778811223344, F_ZNCV
    testl_rr swapl, r0, r1, 0x0000000012345678, F_ZNCV, 0x1234567800000000, F_ZNCV
    testl_rr swapl, r0, r1, 0x1234567800000000, F_ZNCV, 0x0000000012345678, F_ZNCV
    testl_rr swapl, r0, r1, 0xffffffff00000000, F_ZNCV, 0x00000000ffffffff, F_ZNCV
    testl_rr swapl, r0, r1, 0x00000000ffffffff, F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_rr swapl, r0, r1, 0x8000000000000000, F_ZNCV, 0x0000000080000000, F_ZNCV
    testl_rr swapl, r0, r1, 0x0000000080000000, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rr swapl, r0, r1, 0x0000000000000001, F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_rr swapl, r0, r1, 0x0000000100000000, F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_rr swapl, r0, r1, 0xdeadbeefcafef00d, F_ZNCV, 0xcafef00ddeadbeef, F_ZNCV
    testl_rr swapl, r0, r1, 0x1234567812345678, F_ZNCV, 0x1234567812345678, F_ZNCV
    testl_rr swapl, r0, r1, 0xaabbccddeeff0011, F_ZNCV, 0xeeff0011aabbccdd, F_ZNCV
    testl_rr swapl, r0, r1, 0x00ff00ff00ff00ff, F_ZNCV, 0x00ff00ff00ff00ff, F_ZNCV
    testl_rr swapl, r0, r1, 0xff00ff00ff00ff00, F_ZNCV, 0xff00ff00ff00ff00, F_ZNCV
    testl_rr swapl, r0, r1, 0x4000000000000000, F_ZNCV, 0x0000000040000000, F_ZNCV
    testl_rr swapl, r0, r1, 0x7fffffff80000000, F_ZNCV, 0x800000007fffffff, F_ZNCV
    testl_rr swapl, r1, r1, 0x1122334455667788, F_ZNCV, 0x5566778811223344, F_ZNCV
    testl_rr swapl, r1, r1, 0x8000000000000001, F_ZNCV, 0x0000000180000000, F_ZNCV

    /* swapl b, u6 */
    testl_ri swapl, r0, 0x0, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_ri swapl, r0, 0x1, F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_ri swapl, r0, 0x3f, F_ZNCV, 0x0000003f00000000, F_ZNCV

    /* swapl b, limm: limm is zero-extended */
    testl_ri swapl, r0, 0x12345678, F_ZNCV, 0x1234567800000000, F_ZNCV
    testl_ri swapl, r0, 0xaabbccdd, F_ZNCV, 0xaabbccdd00000000, F_ZNCV
    testl_ri swapl, r0, 0x80000000, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_ri swapl, r0, 0xffffffff, F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_ri swapl, r0, 0x1, F_ZNCV, 0x0000000100000000, F_ZNCV

    /* swapl.f */
    testl_rr swapl.f, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr swapl.f, r0, r1, 0x0000000080000000, F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rr swapl.f, r0, r1, 0x0000000100000000, F_ZNCV, 0x0000000000000001, F_C | F_V
    testl_rr swapl.f, r0, r1, 0x00000000ffffffff, F_ZNCV, 0xffffffff00000000, F_N | F_C | F_V
    testl_rr swapl.f, r0, r1, 0xffffffff00000000, F_ZNCV, 0x00000000ffffffff, F_C | F_V
    testl_rr swapl.f, r0, r1, 0x0000000012345678, F_ZNCV, 0x1234567800000000, F_C | F_V
    testl_rr swapl.f, r0, r1, 0x4000000000000000, F_ZNCV, 0x0000000040000000, F_C | F_V
    testl_rr swapl.f, r0, r1, 0x0000000080000000, 0, 0x8000000000000000, F_N
    testl_rr swapl.f, r0, r1, 0x0000000000000001, F_Z | F_N, 0x0000000100000000, 0
    testl_rr swapl.f, r0, r1, 0x0000000100000000, F_C | F_V, 0x0000000000000001, F_C | F_V
    testl_rr swapl.f, r0, r1, 0x8000000000000000, 0, 0x0000000080000000, 0
    testl_ri swapl.f, r0, 0x0, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_ri swapl.f, r0, 0x80000000, F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_ri swapl.f, r0, 0x12345678, F_C, 0x1234567800000000, F_C
    testl_ri swapl.f, r0, 0xffffffff, F_V, 0xffffffff00000000, F_N | F_V
    testl_ri swapl.f, r0, 0x1, 0, 0x0000000100000000, 0
    testl_ri swapl.f, r0, 0x80000000, 0, 0x8000000000000000, F_N

    test_end
