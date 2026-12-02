/*
 * LSR8: a = b >> 8, logical
 */

#include "macros.inc"

    test_begin

    /* lsr8 b, c */
    test_rr lsr8, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr lsr8, r0, r1, 0xff, F_ZNCV, 0, F_ZNCV
    test_rr lsr8, r0, r1, 0xff00, F_ZNCV, 0xff, F_ZNCV
    test_rr lsr8, r0, r1, 0x12345678, F_ZNCV, 0x00123456, F_ZNCV
    test_rr lsr8, r0, r1, 0x80000000, F_ZNCV, 0x00800000, F_ZNCV
    test_rr lsr8, r0, r1, 0xffffffff, F_ZNCV, 0x00ffffff, F_ZNCV
    test_rr lsr8, r0, r1, 0xff000000, F_ZNCV, 0x00ff0000, F_ZNCV
    test_rr lsr8, r0, r1, 0xfffffffe, F_ZNCV, 0x00ffffff, F_ZNCV
    test_rr lsr8, r1, r1, 0x12345678, F_ZNCV, 0x00123456, F_ZNCV
    test_rr lsr8, r1, r1, 0x80000000, F_ZNCV, 0x00800000, F_ZNCV

    /* lsr8 b, u6 */
    test_ri lsr8, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri lsr8, r0, 1, F_ZNCV, 0, F_ZNCV
    test_ri lsr8, r0, 63, F_ZNCV, 0, F_ZNCV

    /* lsr8 b, limm */
    test_ri lsr8, r0, 0x12345678, F_ZNCV, 0x00123456, F_ZNCV
    test_ri lsr8, r0, 0x80000000, F_ZNCV, 0x00800000, F_ZNCV
    test_ri lsr8, r0, 0xffffffff, F_ZNCV, 0x00ffffff, F_ZNCV
    test_ri lsr8, r0, 0xff, F_ZNCV, 0, F_ZNCV

    /* lsr8.f */
    test_rr lsr8.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsr8.f, r0, r1, 0xff, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsr8.f, r0, r1, 0x80, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsr8.f, r0, r1, 0x80000000, F_ZNCV, 0x00800000, F_C | F_V
    test_rr lsr8.f, r0, r1, 0xffffffff, F_ZNCV, 0x00ffffff, F_C | F_V
    test_rr lsr8.f, r0, r1, 0xff000000, F_ZNCV, 0x00ff0000, F_C | F_V
    test_rr lsr8.f, r0, r1, 0x12345678, F_ZNCV, 0x00123456, F_C | F_V
    test_rr lsr8.f, r0, r1, 0x80000000, 0, 0x00800000, 0

    test_end
