/*
 * FLSL: a = index of the highest set bit of the 64-bit b, 0 if b is zero
 */

#include "macros64.inc"

    test_begin

    /* flsl b, c: a single bit */
    testl_rr flsl, r0, r1, 0x0000000000000001, F_ZNCV, 0, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000000000002, F_ZNCV, 1, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000000000080, F_ZNCV, 7, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000000010000, F_ZNCV, 16, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000040000000, F_ZNCV, 30, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000080000000, F_ZNCV, 31, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000100000000, F_ZNCV, 32, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000200000000, F_ZNCV, 33, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000008000000000, F_ZNCV, 39, F_ZNCV
    testl_rr flsl, r0, r1, 0x0001000000000000, F_ZNCV, 48, F_ZNCV
    testl_rr flsl, r0, r1, 0x2000000000000000, F_ZNCV, 61, F_ZNCV
    testl_rr flsl, r0, r1, 0x4000000000000000, F_ZNCV, 62, F_ZNCV
    testl_rr flsl, r0, r1, 0x8000000000000000, F_ZNCV, 63, F_ZNCV

    /* flsl b, c: many bits */
    testl_rr flsl, r0, r1, 0xffffffffffffffff, F_ZNCV, 63, F_ZNCV
    testl_rr flsl, r0, r1, 0x7fffffffffffffff, F_ZNCV, 62, F_ZNCV
    testl_rr flsl, r0, r1, 0x3fffffffffffffff, F_ZNCV, 61, F_ZNCV
    testl_rr flsl, r0, r1, 0x00000000ffffffff, F_ZNCV, 31, F_ZNCV
    testl_rr flsl, r0, r1, 0x00000001ffffffff, F_ZNCV, 32, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000ffffffffffff, F_ZNCV, 47, F_ZNCV
    testl_rr flsl, r0, r1, 0x8000000000000001, F_ZNCV, 63, F_ZNCV
    testl_rr flsl, r0, r1, 0xffffffff00000000, F_ZNCV, 63, F_ZNCV
    testl_rr flsl, r0, r1, 0x00000000deadbeef, F_ZNCV, 31, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000012345670, F_ZNCV, 28, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000112345670, F_ZNCV, 32, F_ZNCV
    testl_rr flsl, r0, r1, 0x12345678deadbeef, F_ZNCV, 60, F_ZNCV
    testl_rr flsl, r0, r1, 0x0040000000000000, F_ZNCV, 54, F_ZNCV
    testl_rr flsl, r0, r1, 0x0000000000000000, F_ZNCV, 0, F_ZNCV
    testl_rr flsl, r1, r1, 0x0000000400000000, F_ZNCV, 34, F_ZNCV
    testl_rr flsl, r1, r1, 0x8000000000000000, F_ZNCV, 63, F_ZNCV

    /* flsl b, u6 */
    testl_ri flsl, r0, 0, F_ZNCV, 0, F_ZNCV
    testl_ri flsl, r0, 1, F_ZNCV, 0, F_ZNCV
    testl_ri flsl, r0, 3, F_ZNCV, 1, F_ZNCV
    testl_ri flsl, r0, 32, F_ZNCV, 5, F_ZNCV
    testl_ri flsl, r0, 63, F_ZNCV, 5, F_ZNCV

    /* flsl b, limm */
    testl_ri flsl, r0, 0xdeadbeef, F_ZNCV, 31, F_ZNCV  /* limm is zero-extended */
    testl_ri flsl, r0, 0x80000000, F_ZNCV, 31, F_ZNCV
    testl_ri flsl, r0, 0x00010000, F_ZNCV, 16, F_ZNCV
    testl_ri flsl, r0, 0x7fffffff, F_ZNCV, 30, F_ZNCV
    testl_ri flsl, r0, 0xffffffff, F_ZNCV, 31, F_ZNCV

    /* flsl.f */
    testl_rr flsl.f, r0, r1, 0x0000000000000000, F_ZNCV, 0, F_Z | F_C | F_V
    testl_rr flsl.f, r0, r1, 0x0000000000000001, F_ZNCV, 0, F_C | F_V
    testl_rr flsl.f, r0, r1, 0x0000000080000000, F_ZNCV, 31, F_C | F_V
    testl_rr flsl.f, r0, r1, 0x0000000100000000, F_ZNCV, 32, F_C | F_V
    testl_rr flsl.f, r0, r1, 0x4000000000000000, F_ZNCV, 62, F_C | F_V
    testl_rr flsl.f, r0, r1, 0x8000000000000000, F_ZNCV, 63, F_N | F_C | F_V
    testl_rr flsl.f, r0, r1, 0xffffffffffffffff, F_ZNCV, 63, F_N | F_C | F_V
    testl_rr flsl.f, r0, r1, 0x00000000ffffffff, F_ZNCV, 31, F_C | F_V
    testl_rr flsl.f, r0, r1, 0x8000000000000000, 0, 63, F_N
    testl_rr flsl.f, r0, r1, 0x4000000000000000, F_N, 62, 0
    testl_rr flsl.f, r0, r1, 0, F_N, 0, F_Z
    testl_ri flsl.f, r0, 0, F_V, 0, F_Z | F_V
    testl_ri flsl.f, r0, 32, F_V, 5, F_V
    testl_ri flsl.f, r0, 0xdeadbeef, F_C, 31, F_C  /* limm is zero-extended */
    testl_ri flsl.f, r0, 0x80000000, F_ZNCV, 31, F_C | F_V

    test_end
