/*
 * LSL16: a = b << 16
 */

#include "macros.inc"

    test_begin

    /* lsl16 b, c */
    test_rr lsl16, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr lsl16, r0, r1, 1, F_ZNCV, 0x10000, F_ZNCV
    test_rr lsl16, r0, r1, 0xffff, F_ZNCV, 0xffff0000, F_ZNCV
    test_rr lsl16, r0, r1, 0x7fff, F_ZNCV, 0x7fff0000, F_ZNCV
    test_rr lsl16, r0, r1, 0x12345678, F_ZNCV, 0x56780000, F_ZNCV
    test_rr lsl16, r0, r1, 0xffff0000, F_ZNCV, 0, F_ZNCV
    test_rr lsl16, r0, r1, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_rr lsl16, r0, r1, 0xdead0000, F_ZNCV, 0, F_ZNCV
    test_rr lsl16, r0, r1, 0x00008000, F_ZNCV, 0x80000000, F_ZNCV
    test_rr lsl16, r0, r1, 0xffff8000, F_ZNCV, 0x80000000, F_ZNCV
    test_rr lsl16, r0, r1, 0xffffffff, F_ZNCV, 0xffff0000, F_ZNCV
    test_rr lsl16, r1, r1, 0x12345678, F_ZNCV, 0x56780000, F_ZNCV
    test_rr lsl16, r1, r1, 0xffff0000, F_ZNCV, 0, F_ZNCV

    /* lsl16 b, u6 */
    test_ri lsl16, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri lsl16, r0, 1, F_ZNCV, 0x10000, F_ZNCV
    test_ri lsl16, r0, 5, F_ZNCV, 0x50000, F_ZNCV
    test_ri lsl16, r0, 63, F_ZNCV, 0x3f0000, F_ZNCV

    /* lsl16 b, limm */
    test_ri lsl16, r0, 0x12345678, F_ZNCV, 0x56780000, F_ZNCV
    test_ri lsl16, r0, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_ri lsl16, r0, 0xffffffff, F_ZNCV, 0xffff0000, F_ZNCV
    test_ri lsl16, r0, 0x00008000, F_ZNCV, 0x80000000, F_ZNCV

    /* lsl16.f */
    test_rr lsl16.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsl16.f, r0, r1, 0xffff0000, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsl16.f, r0, r1, 0x80000000, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsl16.f, r0, r1, 0x00008000, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr lsl16.f, r0, r1, 0xffffffff, F_ZNCV, 0xffff0000, F_N | F_C | F_V
    test_rr lsl16.f, r0, r1, 0x12345678, F_ZNCV, 0x56780000, F_C | F_V
    test_rr lsl16.f, r0, r1, 0x00008000, 0, 0x80000000, F_N

    test_end
