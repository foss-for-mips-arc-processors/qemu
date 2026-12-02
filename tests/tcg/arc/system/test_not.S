/*
 * NOT and NOT_S: a = ~b
 */

#include "macros.inc"

    test_begin

    /* not b, c */
    test_rr not, r0, r1, 0, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr not, r0, r1, 0xffffffff, F_ZNCV, 0, F_ZNCV
    test_rr not, r0, r1, 0x12345678, F_ZNCV, 0xedcba987, F_ZNCV
    test_rr not, r1, r1, 0x12345678, F_ZNCV, 0xedcba987, F_ZNCV

    /* not b, u6 and not b, limm */
    test_ri not, r0, 0x3f, F_ZNCV, 0xffffffc0, F_ZNCV
    test_ri not, r0, 0x12345678, F_ZNCV, 0xedcba987, F_ZNCV

    /* not.f */
    test_rr not.f, r0, r1, 0xffffffff, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr not.f, r0, r1, 0x7fffffff, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr not.f, r0, r1, 0xffffff00, F_ZNCV, 0xff, F_C | F_V
    test_rr not.f, r0, r1, 0x7fffffff, 0, 0x80000000, F_N

    /* not_s b, c */
    test_rr not_s, r0, r1, 0, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr not_s, r0, r1, 0xffffffff, F_ZNCV, 0, F_ZNCV
    test_rr not_s, r0, r1, 0x55555555, F_ZNCV, 0xaaaaaaaa, F_ZNCV
    test_rr not_s, r12, r14, 0xcafebabe, 0, 0x35014541, 0
    test_rr not_s, r1, r1, 0x12345678, F_ZNCV, 0xedcba987, F_ZNCV

    test_end
