/*
 * OR and OR_S: a = b | c
 */

#include "macros.inc"

    test_begin

    /* or a, b, c */
    test_rrr or, r0, r1, r2, 0xf0f0f0f0, 0x0f0f0f0f, F_ZNCV, \
             0xffffffff, F_ZNCV
    test_rrr or, r0, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV

    /* or a, b, u6 */
    test_rri or, r0, r1, 0x3f, 0x12345600, F_ZNCV, 0x1234563f, F_ZNCV

    /* or b, b, s12 */
    test_rri or, r1, r1, 0x7ff, 0x10000000, F_ZNCV, 0x100007ff, F_ZNCV
    test_rri or, r1, r1, -2048, 0x12345678, F_ZNCV, 0xfffffe78, F_ZNCV

    /* or a, b, limm and or a, limm, c */
    test_rri or, r0, r1, 0x12345678, 0x10000000, F_ZNCV, 0x12345678, F_ZNCV
    test_rir or, r0, 0x12340000, r2, 0x0000ffff, F_ZNCV, 0x1234ffff, F_ZNCV

    /* or.f */
    test_rrr or.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr or.f, r0, r1, r2, 0x80000000, 0, F_ZNCV, \
             0x80000000, F_N | F_C | F_V
    test_rri or.f, r0, r1, 0, 0x12345678, F_ZNCV, 0x12345678, F_C | F_V
    test_rrr or.f, r0, r1, r2, 0x80000000, 0, 0, 0x80000000, F_N

    /* or.cc b, b, u6 */
    test_rri or.eq, r0, r0, 0x15, 0x40, F_Z, 0x55, F_Z
    test_rri or.eq, r0, r0, 0x15, 0x40, 0, 0x40, 0

    /* or_s b, b, c */
    test_rrr or_s, r1, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr or_s, r1, r1, r2, 0xf0f0f0f0, 0x0f0f0f0f, F_ZNCV, \
             0xffffffff, F_ZNCV
    test_rrr or_s, r1, r1, r2, 0x12345678, 0x80000000, F_ZNCV, \
             0x92345678, F_ZNCV
    test_rrr or_s, r14, r14, r15, 0x12340000, 0x00005678, 0, 0x12345678, 0

    test_end
