/*
 * SWAPE: a = b with its bytes in reverse order
 */

#include "macros.inc"

    test_begin

    /* swape b, c */
    test_rr swape, r0, r1, 0x00000000, F_ZNCV, 0x00000000, F_ZNCV
    test_rr swape, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr swape, r0, r1, 0x12345678, F_ZNCV, 0x78563412, F_ZNCV
    test_rr swape, r0, r1, 0xaabbccdd, F_ZNCV, 0xddccbbaa, F_ZNCV
    test_rr swape, r0, r1, 0xdeadbeef, F_ZNCV, 0xefbeadde, F_ZNCV
    test_rr swape, r0, r1, 0x000000ff, F_ZNCV, 0xff000000, F_ZNCV
    test_rr swape, r0, r1, 0x0000ff00, F_ZNCV, 0x00ff0000, F_ZNCV
    test_rr swape, r0, r1, 0x00ff0000, F_ZNCV, 0x0000ff00, F_ZNCV
    test_rr swape, r0, r1, 0xff000000, F_ZNCV, 0x000000ff, F_ZNCV
    test_rr swape, r0, r1, 0x80000000, F_ZNCV, 0x00000080, F_ZNCV
    test_rr swape, r0, r1, 0x00000080, F_ZNCV, 0x80000000, F_ZNCV
    test_rr swape, r0, r1, 0x12344321, F_ZNCV, 0x21433412, F_ZNCV
    test_rr swape, r1, r1, 0x12345678, F_ZNCV, 0x78563412, F_ZNCV

    /* swape b, u6 */
    test_ri swape, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri swape, r0, 1, F_ZNCV, 0x01000000, F_ZNCV
    test_ri swape, r0, 63, F_ZNCV, 0x3f000000, F_ZNCV

    /* swape b, limm */
    test_ri swape, r0, 0x12345678, F_ZNCV, 0x78563412, F_ZNCV
    test_ri swape, r0, 0xaabbccdd, F_ZNCV, 0xddccbbaa, F_ZNCV
    test_ri swape, r0, 0x80000000, F_ZNCV, 0x00000080, F_ZNCV

    /* swape.f */
    test_rr swape.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr swape.f, r0, r1, 0x00000080, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr swape.f, r0, r1, 0xff000000, F_ZNCV, 0x000000ff, F_C | F_V
    test_rr swape.f, r0, r1, 0x00000080, 0, 0x80000000, F_N

    test_end
