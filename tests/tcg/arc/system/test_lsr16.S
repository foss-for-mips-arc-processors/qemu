/*
 * LSR16: a = b >> 16, logical
 */

#include "macros.inc"

    test_begin

    /* lsr16 b, c */
    test_rr lsr16, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr lsr16, r0, r1, 0xffff, F_ZNCV, 0, F_ZNCV
    test_rr lsr16, r0, r1, 0xffff0000, F_ZNCV, 0xffff, F_ZNCV
    test_rr lsr16, r0, r1, 0x12345678, F_ZNCV, 0x1234, F_ZNCV
    test_rr lsr16, r0, r1, 0x80000000, F_ZNCV, 0x8000, F_ZNCV
    test_rr lsr16, r0, r1, 0xffffffff, F_ZNCV, 0xffff, F_ZNCV
    test_rr lsr16, r0, r1, 0x12340000, F_ZNCV, 0x1234, F_ZNCV
    test_rr lsr16, r0, r1, 0x00010000, F_ZNCV, 1, F_ZNCV
    test_rr lsr16, r0, r1, 0x80008000, F_ZNCV, 0x8000, F_ZNCV
    test_rr lsr16, r0, r1, 0xfffffffe, F_ZNCV, 0xffff, F_ZNCV
    test_rr lsr16, r1, r1, 0x12345678, F_ZNCV, 0x1234, F_ZNCV
    test_rr lsr16, r1, r1, 0x80000000, F_ZNCV, 0x8000, F_ZNCV

    /* lsr16 b, u6 */
    test_ri lsr16, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri lsr16, r0, 1, F_ZNCV, 0, F_ZNCV
    test_ri lsr16, r0, 63, F_ZNCV, 0, F_ZNCV

    /* lsr16 b, limm */
    test_ri lsr16, r0, 0x12345678, F_ZNCV, 0x1234, F_ZNCV
    test_ri lsr16, r0, 0x80000000, F_ZNCV, 0x8000, F_ZNCV
    test_ri lsr16, r0, 0xffffffff, F_ZNCV, 0xffff, F_ZNCV
    test_ri lsr16, r0, 0xffff, F_ZNCV, 0, F_ZNCV

    /* lsr16.f */
    test_rr lsr16.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsr16.f, r0, r1, 0xffff, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsr16.f, r0, r1, 0x00008000, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsr16.f, r0, r1, 0x80000000, F_ZNCV, 0x8000, F_C | F_V
    test_rr lsr16.f, r0, r1, 0xffffffff, F_ZNCV, 0xffff, F_C | F_V
    test_rr lsr16.f, r0, r1, 0x80008000, F_ZNCV, 0x8000, F_C | F_V
    test_rr lsr16.f, r0, r1, 0xffff0001, F_ZNCV, 0xffff, F_C | F_V
    test_rr lsr16.f, r0, r1, 0x12345678, F_ZNCV, 0x1234, F_C | F_V
    test_rr lsr16.f, r0, r1, 0x80000000, 0, 0x8000, 0

    test_end
