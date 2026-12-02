/*
 * SEXB and SEXB_S: a = sign extended b[7:0]
 */

#include "macros.inc"

    test_begin

    /* sexb b, c */
    test_rr sexb, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr sexb, r0, r1, 0x7f, F_ZNCV, 0x7f, F_ZNCV
    test_rr sexb, r0, r1, 0x80, F_ZNCV, 0xffffff80, F_ZNCV
    test_rr sexb, r0, r1, 0xff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr sexb, r0, r1, 0x12345678, F_ZNCV, 0x78, F_ZNCV
    test_rr sexb, r0, r1, 0xcafebabe, F_ZNCV, 0xffffffbe, F_ZNCV
    test_rr sexb, r1, r1, 0x12345680, F_ZNCV, 0xffffff80, F_ZNCV

    /* sexb b, u6 and sexb b, limm */
    test_ri sexb, r0, 0x3f, F_ZNCV, 0x3f, F_ZNCV
    test_ri sexb, r0, 0x80, F_ZNCV, 0xffffff80, F_ZNCV
    test_ri sexb, r0, 0x12345678, F_ZNCV, 0x78, F_ZNCV
    test_ri sexb, r0, 0xcafebabe, F_ZNCV, 0xffffffbe, F_ZNCV

    /* sexb.f */
    test_rr sexb.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr sexb.f, r0, r1, 0x7f, F_ZNCV, 0x7f, F_C | F_V
    test_rr sexb.f, r0, r1, 0x80, F_ZNCV, 0xffffff80, F_N | F_C | F_V
    test_rr sexb.f, r0, r1, 0xff, F_ZNCV, 0xffffffff, F_N | F_C | F_V
    test_rr sexb.f, r0, r1, 0x80, 0, 0xffffff80, F_N
    test_ri sexb.f, r0, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_ri sexb.f, r0, 0x3f, F_ZNCV, 0x3f, F_C | F_V
    test_ri sexb.f, r0, 0xcafebabe, F_ZNCV, 0xffffffbe, F_N | F_C | F_V
    test_ri sexb.f, r0, 0x12345600, F_ZNCV, 0, F_Z | F_C | F_V

    /* sexb_s b, c */
    test_rr sexb_s, r1, r2, 0x12345680, F_ZNCV, 0xffffff80, F_ZNCV
    test_rr sexb_s, r1, r2, 0x7f, F_ZNCV, 0x7f, F_ZNCV
    test_rr sexb_s, r1, r2, 0, F_ZNCV, 0, F_ZNCV
    test_rr sexb_s, r1, r2, 0xcafebabe, 0, 0xffffffbe, 0
    test_rr sexb_s, r2, r2, 0xcafeba80, F_ZNCV, 0xffffff80, F_ZNCV
    test_rr sexb_s, r13, r12, 0xf0, F_ZNCV, 0xfffffff0, F_ZNCV

    test_end
