/*
 * LSL8: a = b << 8
 */

#include "macros.inc"

    test_begin

    /* lsl8 b, c */
    test_rr lsl8, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr lsl8, r0, r1, 1, F_ZNCV, 0x100, F_ZNCV
    test_rr lsl8, r0, r1, 0xff, F_ZNCV, 0xff00, F_ZNCV
    test_rr lsl8, r0, r1, 0x12345678, F_ZNCV, 0x34567800, F_ZNCV
    test_rr lsl8, r0, r1, 0x01000000, F_ZNCV, 0, F_ZNCV
    test_rr lsl8, r0, r1, 0xff000000, F_ZNCV, 0, F_ZNCV
    test_rr lsl8, r0, r1, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_rr lsl8, r0, r1, 0x00800000, F_ZNCV, 0x80000000, F_ZNCV
    test_rr lsl8, r0, r1, 0xff800000, F_ZNCV, 0x80000000, F_ZNCV
    test_rr lsl8, r0, r1, 0x00ffffff, F_ZNCV, 0xffffff00, F_ZNCV
    test_rr lsl8, r0, r1, 0xffffffff, F_ZNCV, 0xffffff00, F_ZNCV
    test_rr lsl8, r1, r1, 0x12345678, F_ZNCV, 0x34567800, F_ZNCV
    test_rr lsl8, r1, r1, 0xff000000, F_ZNCV, 0, F_ZNCV

    /* lsl8 b, u6 */
    test_ri lsl8, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri lsl8, r0, 1, F_ZNCV, 0x100, F_ZNCV
    test_ri lsl8, r0, 5, F_ZNCV, 0x500, F_ZNCV
    test_ri lsl8, r0, 63, F_ZNCV, 0x3f00, F_ZNCV

    /* lsl8 b, limm */
    test_ri lsl8, r0, 0x12345678, F_ZNCV, 0x34567800, F_ZNCV
    test_ri lsl8, r0, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_ri lsl8, r0, 0xffffffff, F_ZNCV, 0xffffff00, F_ZNCV
    test_ri lsl8, r0, 0x00800000, F_ZNCV, 0x80000000, F_ZNCV

    /* lsl8.f */
    test_rr lsl8.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsl8.f, r0, r1, 0xff000000, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsl8.f, r0, r1, 0x80000000, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsl8.f, r0, r1, 0x00800000, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr lsl8.f, r0, r1, 0x00ffffff, F_ZNCV, 0xffffff00, F_N | F_C | F_V
    test_rr lsl8.f, r0, r1, 0x12345678, F_ZNCV, 0x34567800, F_C | F_V
    test_rr lsl8.f, r0, r1, 0x00800000, 0, 0x80000000, F_N

    test_end
