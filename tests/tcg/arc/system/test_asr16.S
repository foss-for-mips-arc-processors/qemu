/*
 * ASR16: a = b >> 16, arithmetic
 */

#include "macros.inc"

    test_begin

    /* asr16 b, c */
    test_rr asr16, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr asr16, r0, r1, 0x0000ffff, F_ZNCV, 0, F_ZNCV
    test_rr asr16, r0, r1, 0x00008000, F_ZNCV, 0, F_ZNCV
    test_rr asr16, r0, r1, 0x12345678, F_ZNCV, 0x1234, F_ZNCV
    test_rr asr16, r0, r1, 0x7fff0000, F_ZNCV, 0x7fff, F_ZNCV
    test_rr asr16, r0, r1, 0x80000000, F_ZNCV, 0xffff8000, F_ZNCV
    test_rr asr16, r0, r1, 0xffff0000, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr asr16, r0, r1, 0xfedcba98, F_ZNCV, 0xfffffedc, F_ZNCV
    test_rr asr16, r0, r1, 0xffff1234, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr asr16, r0, r1, 0x80001234, F_ZNCV, 0xffff8000, F_ZNCV
    test_rr asr16, r1, r1, 0x12345678, F_ZNCV, 0x1234, F_ZNCV
    test_rr asr16, r1, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV

    /* asr16 b, u6 */
    test_ri asr16, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri asr16, r0, 1, F_ZNCV, 0, F_ZNCV
    test_ri asr16, r0, 63, F_ZNCV, 0, F_ZNCV

    /* asr16 b, limm */
    test_ri asr16, r0, 0x12345678, F_ZNCV, 0x1234, F_ZNCV
    test_ri asr16, r0, 0x80000000, F_ZNCV, 0xffff8000, F_ZNCV
    test_ri asr16, r0, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_ri asr16, r0, 0x0000ffff, F_ZNCV, 0, F_ZNCV

    /* asr16.f */
    test_rr asr16.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr asr16.f, r0, r1, 0x0000ffff, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr asr16.f, r0, r1, 0x00007fff, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr asr16.f, r0, r1, 0x80000000, F_ZNCV, 0xffff8000, F_N | F_C | F_V
    test_rr asr16.f, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_N | F_C | F_V
    test_rr asr16.f, r0, r1, 0x12345678, F_ZNCV, 0x1234, F_C | F_V
    test_rr asr16.f, r0, r1, 0x80000000, 0, 0xffff8000, F_N

    test_end
