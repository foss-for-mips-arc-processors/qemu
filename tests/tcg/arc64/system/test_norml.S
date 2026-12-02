/*
 * NORML: a = the left shift that normalizes b as a signed 64-bit value
 */

#include "macros64.inc"

    test_begin

    /* norml b, c: zero and -1 */
    testl_rr norml, r0, r1, 0x0000000000000000, F_ZNCV, 63, F_ZNCV
    testl_rr norml, r0, r1, 0xffffffffffffffff, F_ZNCV, 63, F_ZNCV

    /* norml b, c: positive values */
    testl_rr norml, r0, r1, 0x0000000000000001, F_ZNCV, 62, F_ZNCV
    testl_rr norml, r0, r1, 0x0000000000000002, F_ZNCV, 61, F_ZNCV
    testl_rr norml, r0, r1, 0x0000000000000003, F_ZNCV, 61, F_ZNCV
    testl_rr norml, r0, r1, 0x0000000000000005, F_ZNCV, 60, F_ZNCV
    testl_rr norml, r0, r1, 0x0000000000008000, F_ZNCV, 47, F_ZNCV
    testl_rr norml, r0, r1, 0x0000000000010000, F_ZNCV, 46, F_ZNCV
    testl_rr norml, r0, r1, 0x000000007fffffff, F_ZNCV, 32, F_ZNCV
    testl_rr norml, r0, r1, 0x0000000080000000, F_ZNCV, 31, F_ZNCV
    testl_rr norml, r0, r1, 0x00000000ffffffff, F_ZNCV, 31, F_ZNCV
    testl_rr norml, r0, r1, 0x0000000100000000, F_ZNCV, 30, F_ZNCV
    testl_rr norml, r0, r1, 0x0000000200000000, F_ZNCV, 29, F_ZNCV
    testl_rr norml, r0, r1, 0x0000000012345678, F_ZNCV, 34, F_ZNCV
    testl_rr norml, r0, r1, 0x00000000deadbeef, F_ZNCV, 31, F_ZNCV
    testl_rr norml, r0, r1, 0x12345678deadbeef, F_ZNCV, 2, F_ZNCV
    testl_rr norml, r0, r1, 0x1fffffffffffffff, F_ZNCV, 2, F_ZNCV
    testl_rr norml, r0, r1, 0x2000000000000000, F_ZNCV, 1, F_ZNCV
    testl_rr norml, r0, r1, 0x3fffffffffffffff, F_ZNCV, 1, F_ZNCV
    testl_rr norml, r0, r1, 0x4000000000000000, F_ZNCV, 0, F_ZNCV
    testl_rr norml, r0, r1, 0x7fffffffffffffff, F_ZNCV, 0, F_ZNCV

    /* norml b, c: negative values */
    testl_rr norml, r0, r1, 0xfffffffffffffffe, F_ZNCV, 62, F_ZNCV
    testl_rr norml, r0, r1, 0xfffffffffffffffd, F_ZNCV, 61, F_ZNCV
    testl_rr norml, r0, r1, 0xfffffffffffffffc, F_ZNCV, 61, F_ZNCV
    testl_rr norml, r0, r1, 0xffffffffffff7fff, F_ZNCV, 47, F_ZNCV
    testl_rr norml, r0, r1, 0xfffffffffffeffff, F_ZNCV, 46, F_ZNCV
    testl_rr norml, r0, r1, 0xffffffff80000000, F_ZNCV, 32, F_ZNCV
    testl_rr norml, r0, r1, 0xffffffff7fffffff, F_ZNCV, 31, F_ZNCV
    testl_rr norml, r0, r1, 0xffffffff00000000, F_ZNCV, 31, F_ZNCV
    testl_rr norml, r0, r1, 0xfffffffeffffffff, F_ZNCV, 30, F_ZNCV
    testl_rr norml, r0, r1, 0xfffffffe00000000, F_ZNCV, 30, F_ZNCV
    testl_rr norml, r0, r1, 0xdeadbeef12345678, F_ZNCV, 1, F_ZNCV
    testl_rr norml, r0, r1, 0xe000000000000000, F_ZNCV, 2, F_ZNCV
    testl_rr norml, r0, r1, 0xc000000000000000, F_ZNCV, 1, F_ZNCV
    testl_rr norml, r0, r1, 0xbfffffffffffffff, F_ZNCV, 0, F_ZNCV
    testl_rr norml, r0, r1, 0x8000000000000000, F_ZNCV, 0, F_ZNCV
    testl_rr norml, r1, r1, 0x0000000000000001, F_ZNCV, 62, F_ZNCV
    testl_rr norml, r1, r1, 0xc000000000000000, F_ZNCV, 1, F_ZNCV

    /* norml b, u6 */
    testl_ri norml, r0, 0, F_ZNCV, 63, F_ZNCV
    testl_ri norml, r0, 1, F_ZNCV, 62, F_ZNCV
    testl_ri norml, r0, 3, F_ZNCV, 61, F_ZNCV
    testl_ri norml, r0, 5, F_ZNCV, 60, F_ZNCV
    testl_ri norml, r0, 32, F_ZNCV, 57, F_ZNCV
    testl_ri norml, r0, 63, F_ZNCV, 57, F_ZNCV

    /* norml b, limm: limm is zero-extended */
    testl_ri norml, r0, 0x12345678, F_ZNCV, 34, F_ZNCV
    testl_ri norml, r0, 0x7fffffff, F_ZNCV, 32, F_ZNCV
    testl_ri norml, r0, 0x80000000, F_ZNCV, 31, F_ZNCV
    testl_ri norml, r0, 0xfffffffe, F_ZNCV, 31, F_ZNCV
    testl_ri norml, r0, 0xffffffff, F_ZNCV, 31, F_ZNCV

    /* norml.f */
    testl_rr norml.f, r0, r1, 0x0000000000000000, F_ZNCV, 63, F_Z | F_C | F_V
    testl_rr norml.f, r0, r1, 0xffffffffffffffff, F_ZNCV, 63, F_N | F_C | F_V
    testl_rr norml.f, r0, r1, 0x0000000000000001, F_ZNCV, 62, F_C | F_V
    testl_rr norml.f, r0, r1, 0x0000000080000000, F_ZNCV, 31, F_C | F_V
    testl_rr norml.f, r0, r1, 0x00000000ffffffff, F_ZNCV, 31, F_C | F_V
    testl_rr norml.f, r0, r1, 0x4000000000000000, F_ZNCV, 0, F_C | F_V
    testl_rr norml.f, r0, r1, 0x8000000000000000, F_ZNCV, 0, F_N | F_C | F_V
    testl_rr norml.f, r0, r1, 0xffffffff80000000, F_ZNCV, 32, F_N | F_C | F_V
    testl_rr norml.f, r0, r1, 0x8000000000000000, 0, 0, F_N
    testl_rr norml.f, r0, r1, 0x4000000000000000, F_N, 0, 0
    testl_rr norml.f, r0, r1, 0, F_N, 63, F_Z
    testl_ri norml.f, r0, 0, F_V, 63, F_Z | F_V
    testl_ri norml.f, r0, 5, F_V, 60, F_V
    testl_ri norml.f, r0, 0xdeadbeef, F_C, 31, F_C  /* limm is zero-extended */
    testl_ri norml.f, r0, 0x80000000, F_ZNCV, 31, F_C | F_V

    test_end
