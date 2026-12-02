/*
 * SWAPEL: a = b with its 8 bytes in reverse order
 */

#include "macros64.inc"

    test_begin

    /* swapel b, c */
    testl_rr swapel, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr swapel, r0, r1, 0xffffffffffffffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr swapel, r0, r1, 0x1122334455667788, F_ZNCV, 0x8877665544332211, F_ZNCV
    testl_rr swapel, r0, r1, 0x0000000012345678, F_ZNCV, 0x7856341200000000, F_ZNCV
    testl_rr swapel, r0, r1, 0x1234567800000000, F_ZNCV, 0x0000000078563412, F_ZNCV
    testl_rr swapel, r0, r1, 0xffffffff00000000, F_ZNCV, 0x00000000ffffffff, F_ZNCV
    testl_rr swapel, r0, r1, 0x00000000ffffffff, F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_rr swapel, r0, r1, 0x8000000000000000, F_ZNCV, 0x0000000000000080, F_ZNCV
    testl_rr swapel, r0, r1, 0x0000000000000080, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rr swapel, r0, r1, 0x0000000000000001, F_ZNCV, 0x0100000000000000, F_ZNCV
    testl_rr swapel, r0, r1, 0x00000000000000ff, F_ZNCV, 0xff00000000000000, F_ZNCV
    testl_rr swapel, r0, r1, 0x00000000ff000000, F_ZNCV, 0x000000ff00000000, F_ZNCV
    testl_rr swapel, r0, r1, 0x000000ff00000000, F_ZNCV, 0x00000000ff000000, F_ZNCV
    testl_rr swapel, r0, r1, 0xff00000000000000, F_ZNCV, 0x00000000000000ff, F_ZNCV
    testl_rr swapel, r0, r1, 0x00ff000000000000, F_ZNCV, 0x000000000000ff00, F_ZNCV
    testl_rr swapel, r0, r1, 0xdeadbeefcafef00d, F_ZNCV, 0x0df0fecaefbeadde, F_ZNCV
    testl_rr swapel, r0, r1, 0x0102030405060708, F_ZNCV, 0x0807060504030201, F_ZNCV
    testl_rr swapel, r0, r1, 0x0000000080000000, F_ZNCV, 0x0000008000000000, F_ZNCV
    testl_rr swapel, r0, r1, 0xaabbccddeeff0011, F_ZNCV, 0x1100ffeeddccbbaa, F_ZNCV
    testl_rr swapel, r0, r1, 0x123456789abcdef0, F_ZNCV, 0xf0debc9a78563412, F_ZNCV
    testl_rr swapel, r0, r1, 0x1234567887654321, F_ZNCV, 0x2143658778563412, F_ZNCV
    testl_rr swapel, r1, r1, 0x1122334455667788, F_ZNCV, 0x8877665544332211, F_ZNCV
    testl_rr swapel, r1, r1, 0x0000000000000080, F_ZNCV, 0x8000000000000000, F_ZNCV

    /* swapel b, u6 */
    testl_ri swapel, r0, 0x0, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_ri swapel, r0, 0x1, F_ZNCV, 0x0100000000000000, F_ZNCV
    testl_ri swapel, r0, 0x3f, F_ZNCV, 0x3f00000000000000, F_ZNCV

    /* swapel b, limm: limm is zero-extended */
    testl_ri swapel, r0, 0x12345678, F_ZNCV, 0x7856341200000000, F_ZNCV
    testl_ri swapel, r0, 0xaabbccdd, F_ZNCV, 0xddccbbaa00000000, F_ZNCV
    testl_ri swapel, r0, 0x80000000, F_ZNCV, 0x0000008000000000, F_ZNCV
    testl_ri swapel, r0, 0xffffffff, F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_ri swapel, r0, 0x1, F_ZNCV, 0x0100000000000000, F_ZNCV
    testl_ri swapel, r0, 0x80, F_ZNCV, 0x8000000000000000, F_ZNCV

    /* swapel.f */
    testl_rr swapel.f, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr swapel.f, r0, r1, 0x0000000000000080, F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rr swapel.f, r0, r1, 0x0000000100000000, F_ZNCV, 0x0000000001000000, F_C | F_V
    testl_rr swapel.f, r0, r1, 0x00000000000000ff, F_ZNCV, 0xff00000000000000, F_N | F_C | F_V
    testl_rr swapel.f, r0, r1, 0x0000000012345678, F_ZNCV, 0x7856341200000000, F_C | F_V
    testl_rr swapel.f, r0, r1, 0xff00000000000000, F_ZNCV, 0x00000000000000ff, F_C | F_V
    testl_rr swapel.f, r0, r1, 0x0000000000000001, 0, 0x0100000000000000, 0
    testl_rr swapel.f, r0, r1, 0x0000000000000080, F_Z | F_N, 0x8000000000000000, F_N
    testl_rr swapel.f, r0, r1, 0x00000000000000ff, F_C | F_V, 0xff00000000000000, F_N | F_C | F_V
    testl_rr swapel.f, r0, r1, 0x8000000000000000, 0, 0x0000000000000080, 0
    testl_rr swapel.f, r0, r1, 0x0000000000000100, 0, 0x0001000000000000, 0
    testl_ri swapel.f, r0, 0x0, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_ri swapel.f, r0, 0x80000000, F_ZNCV, 0x0000008000000000, F_C | F_V
    testl_ri swapel.f, r0, 0x12345678, F_C, 0x7856341200000000, F_C
    testl_ri swapel.f, r0, 0xffffffff, F_V, 0xffffffff00000000, F_N | F_V
    testl_ri swapel.f, r0, 0x1, 0, 0x0100000000000000, 0
    testl_ri swapel.f, r0, 0x80, 0, 0x8000000000000000, F_N

    test_end
