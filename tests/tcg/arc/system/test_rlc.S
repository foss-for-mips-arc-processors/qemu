/*
 * RLC: b = (c << 1) | C
 */

#include "macros.inc"

    test_begin

    /* rlc b, c: C is 0 */
    test_rr rlc, r0, r1, 0x12345678, F_ZNV, 0x2468acf0, F_ZNV
    test_rr rlc, r0, r1, 1, F_ZNV, 2, F_ZNV
    test_rr rlc, r0, r1, 0, F_ZNV, 0, F_ZNV
    test_rr rlc, r0, r1, 0x80000000, F_ZNV, 0, F_ZNV
    test_rr rlc, r1, r1, 0x12345678, F_ZNV, 0x2468acf0, F_ZNV

    /* rlc b, c: C is 1 */
    test_rr rlc, r0, r1, 0x12345678, F_ZNCV, 0x2468acf1, F_ZNCV
    test_rr rlc, r0, r1, 0, F_ZNCV, 1, F_ZNCV
    test_rr rlc, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr rlc, r0, r1, 0x80000000, F_ZNCV, 1, F_ZNCV
    test_rr rlc, r1, r1, 0x55555555, F_ZNCV, 0xaaaaaaab, F_ZNCV

    /* rlc b, u6 */
    test_ri rlc, r0, 0, F_ZNV, 0, F_ZNV
    test_ri rlc, r0, 0, F_ZNCV, 1, F_ZNCV
    test_ri rlc, r0, 5, F_ZNV, 10, F_ZNV
    test_ri rlc, r0, 5, F_ZNCV, 11, F_ZNCV
    test_ri rlc, r0, 0x3f, F_ZNV, 0x7e, F_ZNV
    test_ri rlc, r0, 0x3f, F_ZNCV, 0x7f, F_ZNCV

    /* rlc b, limm */
    test_ri rlc, r0, 0x12345678, F_ZNV, 0x2468acf0, F_ZNV
    test_ri rlc, r0, 0x12345678, F_ZNCV, 0x2468acf1, F_ZNCV
    test_ri rlc, r0, 0x80000000, F_ZNV, 0, F_ZNV
    test_ri rlc, r0, 0x80000000, F_ZNCV, 1, F_ZNCV
    test_ri rlc, r0, 0xffffffff, F_ZNV, 0xfffffffe, F_ZNV
    test_ri rlc, r0, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV

    /* rlc.f */
    test_rr rlc.f, r0, r1, 0, F_Z | F_N, 0, F_Z
    test_rr rlc.f, r0, r1, 0, F_Z | F_N | F_C, 1, 0
    test_rr rlc.f, r0, r1, 0x80000000, F_Z | F_N, 0, F_Z | F_C
    test_rr rlc.f, r0, r1, 0x80000000, F_Z | F_N | F_C, 1, F_C
    test_rr rlc.f, r0, r1, 0x40000000, F_Z | F_N, 0x80000000, F_N
    test_rr rlc.f, r0, r1, 0x40000000, F_Z | F_N | F_C, 0x80000001, F_N
    test_rr rlc.f, r0, r1, 0xffffffff, F_Z | F_N, 0xfffffffe, F_N | F_C
    test_rr rlc.f, r0, r1, 0xffffffff, F_Z | F_N | F_C, 0xffffffff, F_N | F_C
    test_rr rlc.f, r0, r1, 0x40000000, 0, 0x80000000, F_N
    test_ri rlc.f, r0, 0, F_Z | F_N, 0, F_Z
    test_ri rlc.f, r0, 0x3f, F_Z | F_N | F_C, 0x7f, 0
    test_ri rlc.f, r0, 0x80000000, F_Z | F_N, 0, F_Z | F_C
    test_ri rlc.f, r0, 0x80000000, F_Z | F_N | F_C, 1, F_C
    test_ri rlc.f, r0, 0xc0000000, F_Z | F_N, 0x80000000, F_N | F_C

    test_end
