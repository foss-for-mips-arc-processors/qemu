/*
 * FFSL: a = index of the lowest set bit of the 64-bit b, 63 if b is zero
 */

#include "macros64.inc"

    test_begin

    /* ffsl b, c: a single bit */
    testl_rr ffsl, r0, r1, 0x0000000000000001, F_ZNCV, 0, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000000000000002, F_ZNCV, 1, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000000000000080, F_ZNCV, 7, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000000000010000, F_ZNCV, 16, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000000040000000, F_ZNCV, 30, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000000080000000, F_ZNCV, 31, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000000100000000, F_ZNCV, 32, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000000200000000, F_ZNCV, 33, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000008000000000, F_ZNCV, 39, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0001000000000000, F_ZNCV, 48, F_ZNCV
    testl_rr ffsl, r0, r1, 0x2000000000000000, F_ZNCV, 61, F_ZNCV
    testl_rr ffsl, r0, r1, 0x4000000000000000, F_ZNCV, 62, F_ZNCV
    testl_rr ffsl, r0, r1, 0x8000000000000000, F_ZNCV, 63, F_ZNCV

    /* ffsl b, c: many bits */
    testl_rr ffsl, r0, r1, 0xffffffffffffffff, F_ZNCV, 0, F_ZNCV
    testl_rr ffsl, r0, r1, 0xfffffffffffffffe, F_ZNCV, 1, F_ZNCV
    testl_rr ffsl, r0, r1, 0xffffffff00000000, F_ZNCV, 32, F_ZNCV
    testl_rr ffsl, r0, r1, 0xfffffffe00000000, F_ZNCV, 33, F_ZNCV
    testl_rr ffsl, r0, r1, 0xc000000000000000, F_ZNCV, 62, F_ZNCV
    testl_rr ffsl, r0, r1, 0x00000000ffffffff, F_ZNCV, 0, F_ZNCV
    testl_rr ffsl, r0, r1, 0x00000000ffff0000, F_ZNCV, 16, F_ZNCV
    testl_rr ffsl, r0, r1, 0x12345678deadbeef, F_ZNCV, 0, F_ZNCV
    testl_rr ffsl, r0, r1, 0x12345678deadbee0, F_ZNCV, 5, F_ZNCV
    testl_rr ffsl, r0, r1, 0x8000000000000010, F_ZNCV, 4, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000000100000100, F_ZNCV, 8, F_ZNCV
    testl_rr ffsl, r0, r1, 0x1234567800000000, F_ZNCV, 35, F_ZNCV
    testl_rr ffsl, r0, r1, 0xdeadbeef00000000, F_ZNCV, 32, F_ZNCV
    testl_rr ffsl, r0, r1, 0x1234567000000000, F_ZNCV, 36, F_ZNCV
    testl_rr ffsl, r0, r1, 0x0000000000000000, F_ZNCV, 63, F_ZNCV
    testl_rr ffsl, r1, r1, 0x8000000000000000, F_ZNCV, 63, F_ZNCV
    testl_rr ffsl, r1, r1, 0x0000000400000000, F_ZNCV, 34, F_ZNCV

    /* ffsl b, u6 */
    testl_ri ffsl, r0, 0, F_ZNCV, 63, F_ZNCV
    testl_ri ffsl, r0, 1, F_ZNCV, 0, F_ZNCV
    testl_ri ffsl, r0, 2, F_ZNCV, 1, F_ZNCV
    testl_ri ffsl, r0, 32, F_ZNCV, 5, F_ZNCV
    testl_ri ffsl, r0, 63, F_ZNCV, 0, F_ZNCV

    /* ffsl b, limm */
    testl_ri ffsl, r0, 0xdeadbeef, F_ZNCV, 0, F_ZNCV
    testl_ri ffsl, r0, 0x80000000, F_ZNCV, 31, F_ZNCV
    testl_ri ffsl, r0, 0x00010000, F_ZNCV, 16, F_ZNCV
    testl_ri ffsl, r0, 0x12345670, F_ZNCV, 4, F_ZNCV

    /* ffsl.f */
    testl_rr ffsl.f, r0, r1, 0x0000000000000000, F_ZNCV, 63, F_Z | F_C | F_V
    testl_rr ffsl.f, r0, r1, 0x0000000000000001, F_ZNCV, 0, F_C | F_V
    testl_rr ffsl.f, r0, r1, 0x0000000080000000, F_ZNCV, 31, F_C | F_V
    testl_rr ffsl.f, r0, r1, 0x0000000100000000, F_ZNCV, 32, F_C | F_V
    testl_rr ffsl.f, r0, r1, 0x4000000000000000, F_ZNCV, 62, F_C | F_V
    testl_rr ffsl.f, r0, r1, 0x8000000000000000, F_ZNCV, 63, F_N | F_C | F_V
    testl_rr ffsl.f, r0, r1, 0xffffffffffffffff, F_ZNCV, 0, F_N | F_C | F_V
    testl_rr ffsl.f, r0, r1, 0x00000000ffffffff, F_ZNCV, 0, F_C | F_V
    testl_rr ffsl.f, r0, r1, 0x8000000000000000, 0, 63, F_N
    testl_rr ffsl.f, r0, r1, 0x4000000000000000, F_N, 62, 0
    testl_rr ffsl.f, r0, r1, 0, F_N, 63, F_Z
    testl_ri ffsl.f, r0, 0, F_V, 63, F_Z | F_V
    testl_ri ffsl.f, r0, 0xdeadbeef, F_C, 0, F_C
    testl_ri ffsl.f, r0, 0x80000000, F_ZNCV, 31, F_C | F_V  /* limm is zero-extended */

    test_end
