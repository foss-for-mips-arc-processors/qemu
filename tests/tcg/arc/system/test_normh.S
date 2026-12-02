/*
 * NORMH: a = the left shift that normalizes b[15:0] as a signed 16-bit value
 */

#include "macros.inc"

    test_begin

    /* normh b, c */
    test_rr normh, r0, r1, 0x00000000, F_ZNCV, 15, F_ZNCV
    test_rr normh, r0, r1, 0x0000ffff, F_ZNCV, 15, F_ZNCV
    test_rr normh, r0, r1, 0x00000001, F_ZNCV, 14, F_ZNCV
    test_rr normh, r0, r1, 0x0000fffe, F_ZNCV, 14, F_ZNCV
    test_rr normh, r0, r1, 0x00000002, F_ZNCV, 13, F_ZNCV
    test_rr normh, r0, r1, 0x0000fffc, F_ZNCV, 13, F_ZNCV
    test_rr normh, r0, r1, 0x00001fff, F_ZNCV, 2, F_ZNCV
    test_rr normh, r0, r1, 0x00003fff, F_ZNCV, 1, F_ZNCV
    test_rr normh, r0, r1, 0x00004000, F_ZNCV, 0, F_ZNCV
    test_rr normh, r0, r1, 0x00007fff, F_ZNCV, 0, F_ZNCV
    test_rr normh, r0, r1, 0x00008000, F_ZNCV, 0, F_ZNCV
    test_rr normh, r0, r1, 0x0000c000, F_ZNCV, 1, F_ZNCV
    test_rr normh, r0, r1, 0x0000e000, F_ZNCV, 2, F_ZNCV
    test_rr normh, r0, r1, 0xdead0000, F_ZNCV, 15, F_ZNCV
    test_rr normh, r0, r1, 0xdeadffff, F_ZNCV, 15, F_ZNCV
    test_rr normh, r0, r1, 0xdead0001, F_ZNCV, 14, F_ZNCV
    test_rr normh, r0, r1, 0x12348000, F_ZNCV, 0, F_ZNCV
    test_rr normh, r0, r1, 0x12347fff, F_ZNCV, 0, F_ZNCV
    test_rr normh, r1, r1, 0xdead0001, F_ZNCV, 14, F_ZNCV

    /* normh b, u6 */
    test_ri normh, r0, 0, F_ZNCV, 15, F_ZNCV
    test_ri normh, r0, 1, F_ZNCV, 14, F_ZNCV
    test_ri normh, r0, 3, F_ZNCV, 13, F_ZNCV
    test_ri normh, r0, 5, F_ZNCV, 12, F_ZNCV
    test_ri normh, r0, 63, F_ZNCV, 9, F_ZNCV

    /* normh b, limm */
    test_ri normh, r0, 0xdead0000, F_ZNCV, 15, F_ZNCV
    test_ri normh, r0, 0xdeadbeef, F_ZNCV, 0, F_ZNCV
    test_ri normh, r0, 0x00010000, F_ZNCV, 15, F_ZNCV
    test_ri normh, r0, 0x0000fffe, F_ZNCV, 14, F_ZNCV

    /* normh.f */
    test_rr normh.f, r0, r1, 0, F_ZNCV, 15, F_Z | F_C | F_V
    test_rr normh.f, r0, r1, 0xdead0000, F_ZNCV, 15, F_Z | F_C | F_V
    test_rr normh.f, r0, r1, 0x00008000, F_ZNCV, 0, F_N | F_C | F_V
    test_rr normh.f, r0, r1, 0x0000ffff, F_ZNCV, 15, F_N | F_C | F_V
    test_rr normh.f, r0, r1, 1, F_ZNCV, 14, F_C | F_V
    test_rr normh.f, r0, r1, 0xdead0001, F_ZNCV, 14, F_C | F_V
    test_rr normh.f, r0, r1, 0x00008000, 0, 0, F_N

    test_end
