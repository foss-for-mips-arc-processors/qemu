/*
 * EXTB and EXTB_S: a = b & 0xff
 */

#include "macros.inc"

    test_begin

    /* extb b, c */
    test_rr extb, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr extb, r0, r1, 0x7f, F_ZNCV, 0x7f, F_ZNCV
    test_rr extb, r0, r1, 0x80, F_ZNCV, 0x80, F_ZNCV
    test_rr extb, r0, r1, 0xff, F_ZNCV, 0xff, F_ZNCV
    test_rr extb, r0, r1, 0x12345678, F_ZNCV, 0x78, F_ZNCV
    test_rr extb, r0, r1, 0xcafebabe, F_ZNCV, 0xbe, F_ZNCV
    test_rr extb, r0, r1, 0xffffffff, F_ZNCV, 0xff, F_ZNCV
    test_rr extb, r1, r1, 0xcafebabe, F_ZNCV, 0xbe, F_ZNCV

    /* extb b, u6 and extb b, limm */
    test_ri extb, r0, 0x3f, F_ZNCV, 0x3f, F_ZNCV
    test_ri extb, r0, 0x80, F_ZNCV, 0x80, F_ZNCV
    test_ri extb, r0, 0xcafebabe, F_ZNCV, 0xbe, F_ZNCV

    /* extb.f */
    test_rr extb.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr extb.f, r0, r1, 0x80, F_ZNCV, 0x80, F_C | F_V
    test_rr extb.f, r0, r1, 0xff, F_ZNCV, 0xff, F_C | F_V
    test_rr extb.f, r0, r1, 0xffffff00, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr extb.f, r1, r1, 0x12345680, F_ZNCV, 0x80, F_C | F_V
    test_ri extb.f, r0, 0x3f, F_ZNCV, 0x3f, F_C | F_V
    test_ri extb.f, r0, 0xcafebabe, F_ZNCV, 0xbe, F_C | F_V

    /* extb_s b, c */
    test_rr extb_s, r1, r2, 0x12345680, F_ZNCV, 0x80, F_ZNCV
    test_rr extb_s, r1, r2, 0x7f, F_ZNCV, 0x7f, F_ZNCV
    test_rr extb_s, r1, r2, 0, F_ZNCV, 0, F_ZNCV
    test_rr extb_s, r1, r2, 0xcafebabe, 0, 0xbe, 0
    test_rr extb_s, r2, r2, 0xcafeba80, F_ZNCV, 0x80, F_ZNCV
    test_rr extb_s, r13, r12, 0xf0, F_ZNCV, 0xf0, F_ZNCV

    test_end
