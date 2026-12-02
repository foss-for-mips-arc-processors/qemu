/*
 * BCLR and BCLR_S: a = b & ~(1 << (c & 31))
 */

#include "macros.inc"

    test_begin

    /* bclr a, b, c */
    test_rrr bclr, r0, r1, r2, 0xffffffff, 0, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rrr bclr, r0, r1, r2, 0xffffffff, 31, F_ZNCV, 0x7fffffff, F_ZNCV
    test_rrr bclr, r0, r1, r2, 0xffffffff, 32, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rrr bclr, r0, r1, r2, 0xffffffff, 33, F_ZNCV, 0xfffffffd, F_ZNCV
    test_rrr bclr, r0, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV

    /* bclr a, b, u6 */
    test_rri bclr, r0, r1, 4, 0xff, F_ZNCV, 0xef, F_ZNCV
    test_rri bclr, r0, r1, 31, 0xffffffff, F_ZNCV, 0x7fffffff, F_ZNCV
    test_rri bclr, r0, r1, 63, 0xffffffff, F_ZNCV, 0x7fffffff, F_ZNCV

    /* bclr b, b, s12 */
    test_rri bclr, r1, r1, 100, 0xffffffff, F_ZNCV, 0xffffffef, F_ZNCV
    test_rri bclr, r1, r1, -1, 0xffffffff, F_ZNCV, 0x7fffffff, F_ZNCV
    test_rri bclr, r1, r1, -2048, 0xffffffff, F_ZNCV, 0xfffffffe, F_ZNCV

    /* bclr a, b, limm and bclr a, limm, c */
    test_rri bclr, r0, r1, 0x12345678, 0xffffffff, F_ZNCV, 0xfeffffff, F_ZNCV
    test_rir bclr, r0, 0xffffffff, r2, 0, F_ZNCV, 0xfffffffe, F_ZNCV

    /* bclr.f */
    test_rrr bclr.f, r0, r1, r2, 1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri bclr.f, r0, r1, 4, 0xff, F_ZNCV, 0xef, F_C | F_V
    test_rri bclr.f, r0, r1, 0, 0x80000001, F_ZNCV, 0x80000000, \
             F_N | F_C | F_V
    test_rri bclr.f, r0, r1, 0, 0x80000001, 0, 0x80000000, F_N

    /* bclr.cc b, b, u6 */
    test_rri bclr.eq, r0, r0, 4, 0xff, F_Z, 0xef, F_Z
    test_rri bclr.eq, r0, r0, 4, 0xff, 0, 0xff, 0
    test_rri bclr.cs, r0, r0, 24, 0xffffffff, F_C, 0xfeffffff, F_C
    test_rri bclr.cs, r0, r0, 24, 0xffffffff, 0, 0xffffffff, 0

    /* bclr_s b, b, u5 */
    test_rri bclr_s, r0, r0, 0, 0xffffffff, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rri bclr_s, r1, r1, 31, 0xffffffff, F_ZNCV, 0x7fffffff, F_ZNCV
    test_rri bclr_s, r12, r12, 16, 0xffffffff, F_ZNCV, 0xfffeffff, F_ZNCV

    test_end
