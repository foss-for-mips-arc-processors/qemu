/*
 * NEG and NEG_S: a = -b
 */

#include "macros.inc"

    test_begin

    /* neg a, b */
    test_rr neg, r0, r1, 10, F_ZNCV, 0xfffffff6, F_ZNCV
    test_rr neg, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr neg, r0, r1, 0xffffffff, F_ZNCV, 1, F_ZNCV
    test_rr neg, r0, r1, 0x80000000, F_ZNCV, 0x80000000, F_ZNCV

    /* neg.f: the flags of 0 - b */
    test_rr neg.f, r0, r1, 5, F_ZNCV, 0xfffffffb, F_N | F_C
    test_rr neg.f, r0, r1, 0, F_ZNCV, 0, F_Z
    test_rr neg.f, r0, r1, 0x80000000, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr neg.f, r0, r1, 0xffffffff, F_ZNCV, 1, F_C

    /* neg.cc b, b */
    test_rr neg.eq, r0, r0, 5, F_Z, 0xfffffffb, F_Z
    test_rr neg.eq, r0, r0, 5, 0, 5, 0

    /* neg_s b, c */
    test_rr neg_s, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr neg_s, r0, r1, 1, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr neg_s, r0, r1, 0xffffffff, F_ZNCV, 1, F_ZNCV
    test_rr neg_s, r0, r1, 0x12345678, F_ZNCV, 0xedcba988, F_ZNCV
    test_rr neg_s, r0, r1, 0x80000000, F_ZNCV, 0x80000000, F_ZNCV
    test_rr neg_s, r13, r14, 7, F_ZNCV, 0xfffffff9, F_ZNCV
    test_rr neg_s, r1, r1, 5, F_ZNCV, 0xfffffffb, F_ZNCV

    test_end
