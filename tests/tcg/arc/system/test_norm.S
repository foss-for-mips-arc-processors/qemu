/*
 * NORM: a = the left shift that normalizes b as a signed 32-bit value
 */

#include "macros.inc"

    test_begin

    /* norm b, c */
    test_rr norm, r0, r1, 0x00000000, F_ZNCV, 0x1f, F_ZNCV
    test_rr norm, r0, r1, 0xffffffff, F_ZNCV, 0x1f, F_ZNCV
    test_rr norm, r0, r1, 0x00000001, F_ZNCV, 30, F_ZNCV
    test_rr norm, r0, r1, 0xfffffffe, F_ZNCV, 30, F_ZNCV
    test_rr norm, r0, r1, 0x40000000, F_ZNCV, 0, F_ZNCV
    test_rr norm, r0, r1, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_rr norm, r0, r1, 0x7fffffff, F_ZNCV, 0, F_ZNCV
    test_rr norm, r0, r1, 0xc0000000, F_ZNCV, 1, F_ZNCV
    test_rr norm, r0, r1, 0x00000002, F_ZNCV, 29, F_ZNCV
    test_rr norm, r0, r1, 0xfffffffc, F_ZNCV, 29, F_ZNCV
    test_rr norm, r0, r1, 0x00010000, F_ZNCV, 14, F_ZNCV
    test_rr norm, r0, r1, 0xfffeffff, F_ZNCV, 14, F_ZNCV
    test_rr norm, r0, r1, 0x00008000, F_ZNCV, 15, F_ZNCV
    test_rr norm, r0, r1, 0xffff7fff, F_ZNCV, 15, F_ZNCV
    test_rr norm, r1, r1, 0x00000001, F_ZNCV, 30, F_ZNCV

    /* norm b, u6 */
    test_ri norm, r0, 0, F_ZNCV, 0x1f, F_ZNCV
    test_ri norm, r0, 1, F_ZNCV, 30, F_ZNCV
    test_ri norm, r0, 3, F_ZNCV, 29, F_ZNCV
    test_ri norm, r0, 5, F_ZNCV, 28, F_ZNCV
    test_ri norm, r0, 63, F_ZNCV, 25, F_ZNCV

    /* norm b, limm */
    test_ri norm, r0, 0x12345678, F_ZNCV, 2, F_ZNCV
    test_ri norm, r0, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_ri norm, r0, 0xfffffffe, F_ZNCV, 30, F_ZNCV

    /* norm.f */
    test_rr norm.f, r0, r1, 0, F_ZNCV, 0x1f, F_Z | F_C | F_V
    test_rr norm.f, r0, r1, 0xffffffff, F_ZNCV, 0x1f, F_N | F_C | F_V
    test_rr norm.f, r0, r1, 0x80000000, F_ZNCV, 0, F_N | F_C | F_V
    test_rr norm.f, r0, r1, 1, F_ZNCV, 30, F_C | F_V
    test_rr norm.f, r0, r1, 0x80000000, 0, 0, F_N

    test_end
