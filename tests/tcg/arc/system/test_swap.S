/*
 * SWAP: a = (b << 16) | (b >> 16)
 */

#include "macros.inc"

    test_begin

    /* swap b, c */
    test_rr swap, r0, r1, 0x00000000, F_ZNCV, 0x00000000, F_ZNCV
    test_rr swap, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr swap, r0, r1, 0x12345678, F_ZNCV, 0x56781234, F_ZNCV
    test_rr swap, r0, r1, 0xaabbccdd, F_ZNCV, 0xccddaabb, F_ZNCV
    test_rr swap, r0, r1, 0xffff0000, F_ZNCV, 0x0000ffff, F_ZNCV
    test_rr swap, r0, r1, 0x0000ffff, F_ZNCV, 0xffff0000, F_ZNCV
    test_rr swap, r0, r1, 0x80000000, F_ZNCV, 0x00008000, F_ZNCV
    test_rr swap, r0, r1, 0x00008000, F_ZNCV, 0x80000000, F_ZNCV
    test_rr swap, r0, r1, 0x12341234, F_ZNCV, 0x12341234, F_ZNCV
    test_rr swap, r1, r1, 0x12345678, F_ZNCV, 0x56781234, F_ZNCV

    /* swap b, u6 */
    test_ri swap, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri swap, r0, 1, F_ZNCV, 0x10000, F_ZNCV
    test_ri swap, r0, 63, F_ZNCV, 0x3f0000, F_ZNCV

    /* swap b, limm */
    test_ri swap, r0, 0x12345678, F_ZNCV, 0x56781234, F_ZNCV
    test_ri swap, r0, 0xaabbccdd, F_ZNCV, 0xccddaabb, F_ZNCV
    test_ri swap, r0, 0x80000000, F_ZNCV, 0x00008000, F_ZNCV

    /* swap.f */
    test_rr swap.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr swap.f, r0, r1, 0x00008000, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr swap.f, r0, r1, 0xffff0000, F_ZNCV, 0x0000ffff, F_C | F_V
    test_rr swap.f, r0, r1, 0x00008000, 0, 0x80000000, F_N

    test_end
