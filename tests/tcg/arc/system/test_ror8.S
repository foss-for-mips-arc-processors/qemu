/*
 * ROR8: a = b rotated right by 8
 */

#include "macros.inc"

    test_begin

    /* ror8 b, c */
    test_rr ror8, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr ror8, r0, r1, 1, F_ZNCV, 0x01000000, F_ZNCV
    test_rr ror8, r0, r1, 0xff, F_ZNCV, 0xff000000, F_ZNCV
    test_rr ror8, r0, r1, 0xff000000, F_ZNCV, 0x00ff0000, F_ZNCV
    test_rr ror8, r0, r1, 0x12345678, F_ZNCV, 0x78123456, F_ZNCV
    test_rr ror8, r0, r1, 0xcafebabe, F_ZNCV, 0xbecafeba, F_ZNCV
    test_rr ror8, r0, r1, 0xdeadbeef, F_ZNCV, 0xefdeadbe, F_ZNCV
    test_rr ror8, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr ror8, r0, r1, 0x55555555, F_ZNCV, 0x55555555, F_ZNCV
    test_rr ror8, r0, r1, 0xaabbccdd, F_ZNCV, 0xddaabbcc, F_ZNCV
    test_rr ror8, r1, r1, 0xdeadbeef, F_ZNCV, 0xefdeadbe, F_ZNCV
    test_rr ror8, r1, r1, 0x80, F_ZNCV, 0x80000000, F_ZNCV

    /* ror8 b, u6 */
    test_ri ror8, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri ror8, r0, 1, F_ZNCV, 0x01000000, F_ZNCV
    test_ri ror8, r0, 0x10, F_ZNCV, 0x10000000, F_ZNCV
    test_ri ror8, r0, 63, F_ZNCV, 0x3f000000, F_ZNCV

    /* ror8 b, limm */
    test_ri ror8, r0, 0xcafebabe, F_ZNCV, 0xbecafeba, F_ZNCV
    test_ri ror8, r0, 0x12345678, F_ZNCV, 0x78123456, F_ZNCV
    test_ri ror8, r0, 0x80000000, F_ZNCV, 0x00800000, F_ZNCV

    /* ror8.f */
    test_rr ror8.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr ror8.f, r0, r1, 0x12345678, F_ZNCV, 0x78123456, F_C | F_V
    test_rr ror8.f, r0, r1, 0x80, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr ror8.f, r0, r1, 0xdeadbeef, F_ZNCV, 0xefdeadbe, F_N | F_C | F_V
    test_rr ror8.f, r0, r1, 0xdeadbeef, 0, 0xefdeadbe, F_N
    test_ri ror8.f, r0, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_ri ror8.f, r0, 63, F_ZNCV, 0x3f000000, F_C | F_V

    test_end
