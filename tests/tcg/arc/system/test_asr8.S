/*
 * ASR8: a = b >> 8, arithmetic
 */

#include "macros.inc"

    test_begin

    /* asr8 b, c */
    test_rr asr8, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr asr8, r0, r1, 0xff, F_ZNCV, 0, F_ZNCV
    test_rr asr8, r0, r1, 0x12345678, F_ZNCV, 0x00123456, F_ZNCV
    test_rr asr8, r0, r1, 0x7f00, F_ZNCV, 0x7f, F_ZNCV
    test_rr asr8, r0, r1, 0x8000, F_ZNCV, 0x80, F_ZNCV
    test_rr asr8, r0, r1, 0x80000000, F_ZNCV, 0xff800000, F_ZNCV
    test_rr asr8, r0, r1, 0xffffff00, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr asr8, r0, r1, 0xfedcba98, F_ZNCV, 0xfffedcba, F_ZNCV
    test_rr asr8, r0, r1, 0x800000ff, F_ZNCV, 0xff800000, F_ZNCV
    test_rr asr8, r1, r1, 0x12345678, F_ZNCV, 0x00123456, F_ZNCV
    test_rr asr8, r1, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV

    /* asr8 b, u6 */
    test_ri asr8, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri asr8, r0, 1, F_ZNCV, 0, F_ZNCV
    test_ri asr8, r0, 63, F_ZNCV, 0, F_ZNCV

    /* asr8 b, limm */
    test_ri asr8, r0, 0x12345678, F_ZNCV, 0x00123456, F_ZNCV
    test_ri asr8, r0, 0x80000000, F_ZNCV, 0xff800000, F_ZNCV
    test_ri asr8, r0, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_ri asr8, r0, 0x000000ff, F_ZNCV, 0, F_ZNCV

    /* asr8.f */
    test_rr asr8.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr asr8.f, r0, r1, 0xff, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr asr8.f, r0, r1, 0x50, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr asr8.f, r0, r1, 0x80000000, F_ZNCV, 0xff800000, F_N | F_C | F_V
    test_rr asr8.f, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_N | F_C | F_V
    test_rr asr8.f, r0, r1, 0x12345678, F_ZNCV, 0x00123456, F_C | F_V
    test_rr asr8.f, r0, r1, 0x80000000, 0, 0xff800000, F_N

    test_end
