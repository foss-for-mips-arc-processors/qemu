/*
 * SEXBL: a = sign extended b[7:0] to 64 bits
 */

#include "macros64.inc"

    test_begin

    /* sexbl b, c */
    testl_rr sexbl, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexbl, r0, r1, 0x000000000000007f, F_ZNCV, 0x000000000000007f, F_ZNCV
    testl_rr sexbl, r0, r1, 0x0000000000000080, F_ZNCV, 0xffffffffffffff80, F_ZNCV
    testl_rr sexbl, r0, r1, 0x00000000000000ff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr sexbl, r0, r1, 0x0000000000000100, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexbl, r0, r1, 0x000000000000017f, F_ZNCV, 0x000000000000007f, F_ZNCV
    testl_rr sexbl, r0, r1, 0x0000000000000180, F_ZNCV, 0xffffffffffffff80, F_ZNCV
    testl_rr sexbl, r0, r1, 0x0000000012345678, F_ZNCV, 0x0000000000000078, F_ZNCV
    testl_rr sexbl, r0, r1, 0x00000000cafebabe, F_ZNCV, 0xffffffffffffffbe, F_ZNCV
    testl_rr sexbl, r0, r1, 0x00000000ffffff7f, F_ZNCV, 0x000000000000007f, F_ZNCV
    testl_rr sexbl, r0, r1, 0xffffffffffffff7f, F_ZNCV, 0x000000000000007f, F_ZNCV
    testl_rr sexbl, r0, r1, 0xffffffffffffff80, F_ZNCV, 0xffffffffffffff80, F_ZNCV
    testl_rr sexbl, r0, r1, 0xffffffffffffff00, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexbl, r0, r1, 0x1234567812345680, F_ZNCV, 0xffffffffffffff80, F_ZNCV
    testl_rr sexbl, r0, r1, 0x123456781234567f, F_ZNCV, 0x000000000000007f, F_ZNCV
    testl_rr sexbl, r0, r1, 0x8000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexbl, r0, r1, 0xffffffffffffffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr sexbl, r0, r1, 0x00000001000000ff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr sexbl, r0, r1, 0x7fffffffffffff00, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexbl, r0, r1, 0xdeadbeefcafef00d, F_ZNCV, 0x000000000000000d, F_ZNCV
    testl_rr sexbl, r1, r1, 0x1234567812345680, F_ZNCV, 0xffffffffffffff80, F_ZNCV
    testl_rr sexbl, r1, r1, 0xffffffffffffff7f, F_ZNCV, 0x000000000000007f, F_ZNCV

    /* sexbl b, u6 */
    testl_ri sexbl, r0, 0x0, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_ri sexbl, r0, 0x1, F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_ri sexbl, r0, 0x3f, F_ZNCV, 0x000000000000003f, F_ZNCV

    /* sexbl b, limm */
    testl_ri sexbl, r0, 0x7f, F_ZNCV, 0x000000000000007f, F_ZNCV
    testl_ri sexbl, r0, 0x80, F_ZNCV, 0xffffffffffffff80, F_ZNCV
    testl_ri sexbl, r0, 0xff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_ri sexbl, r0, 0x12345678, F_ZNCV, 0x0000000000000078, F_ZNCV
    testl_ri sexbl, r0, 0xcafebabe, F_ZNCV, 0xffffffffffffffbe, F_ZNCV
    testl_ri sexbl, r0, 0x12345600, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_ri sexbl, r0, 0xffffff7f, F_ZNCV, 0x000000000000007f, F_ZNCV

    /* sexbl.f */
    testl_rr sexbl.f, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexbl.f, r0, r1, 0x000000000000007f, F_ZNCV, 0x000000000000007f, F_C | F_V
    testl_rr sexbl.f, r0, r1, 0x0000000000000080, F_ZNCV, 0xffffffffffffff80, F_N | F_C | F_V
    testl_rr sexbl.f, r0, r1, 0x00000000000000ff, F_ZNCV, 0xffffffffffffffff, F_N | F_C | F_V
    testl_rr sexbl.f, r0, r1, 0x0000001234567800, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexbl.f, r0, r1, 0x0000001234567880, F_ZNCV, 0xffffffffffffff80, F_N | F_C | F_V
    testl_rr sexbl.f, r0, r1, 0x8000000000000080, F_ZNCV, 0xffffffffffffff80, F_N | F_C | F_V
    testl_rr sexbl.f, r0, r1, 0x8000000000000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexbl.f, r0, r1, 0x0000000000000080, 0, 0xffffffffffffff80, F_N
    testl_rr sexbl.f, r0, r1, 0x000000000000007f, F_Z | F_N, 0x000000000000007f, 0
    testl_rr sexbl.f, r0, r1, 0x0000000000000000, F_C | F_V, 0x0000000000000000, F_Z | F_C | F_V
    testl_ri sexbl.f, r0, 0x0, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_ri sexbl.f, r0, 0x80, F_ZNCV, 0xffffffffffffff80, F_N | F_C | F_V
    testl_ri sexbl.f, r0, 0xcafebabe, F_C, 0xffffffffffffffbe, F_N | F_C
    testl_ri sexbl.f, r0, 0x12345600, F_V, 0x0000000000000000, F_Z | F_V
    testl_ri sexbl.f, r0, 0x7f, 0, 0x000000000000007f, 0
    testl_ri sexbl.f, r0, 0xff, 0, 0xffffffffffffffff, F_N

    test_end
