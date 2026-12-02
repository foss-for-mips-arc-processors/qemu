/*
 * BXOR: a = b ^ (1 << (c & 31))
 */

#include "macros.inc"

    test_begin

    /* bxor a, b, c */
    test_rrr bxor, r0, r1, r2, 0, 0, F_ZNCV, 1, F_ZNCV
    test_rrr bxor, r0, r1, r2, 1, 0, F_ZNCV, 0, F_ZNCV
    test_rrr bxor, r0, r1, r2, 0, 32, F_ZNCV, 1, F_ZNCV
    test_rrr bxor, r0, r1, r2, 0x80000000, 31, F_ZNCV, 0, F_ZNCV

    /* bxor a, b, u6 */
    test_rri bxor, r0, r1, 7, 0xff, F_ZNCV, 0x7f, F_ZNCV

    /* bxor b, b, s12 */
    test_rri bxor, r1, r1, 100, 0xff, F_ZNCV, 0xef, F_ZNCV
    test_rri bxor, r1, r1, -1, 0, F_ZNCV, 0x80000000, F_ZNCV

    /* bxor a, b, limm and bxor a, limm, c */
    test_rri bxor, r0, r1, 0x12345678, 0, F_ZNCV, 0x01000000, F_ZNCV
    test_rir bxor, r0, 0x12345678, r2, 0, F_ZNCV, 0x12345679, F_ZNCV

    /* bxor.f */
    test_rrr bxor.f, r0, r1, r2, 1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri bxor.f, r0, r1, 31, 0, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rri bxor.f, r0, r1, 7, 0xff, F_ZNCV, 0x7f, F_C | F_V
    test_rri bxor.f, r0, r1, 31, 0, 0, 0x80000000, F_N

    /* bxor.cc b, b, u6 and bxor.cc b, b, limm */
    test_rri bxor.eq, r0, r0, 7, 0xff, F_Z, 0x7f, F_Z
    test_rri bxor.eq, r0, r0, 7, 0xff, 0, 0xff, 0
    test_rri bxor.cs, r0, r0, 0x12345678, 0, F_C, 0x01000000, F_C
    test_rri bxor.cs, r0, r0, 0x12345678, 0, 0, 0, 0

    test_end
