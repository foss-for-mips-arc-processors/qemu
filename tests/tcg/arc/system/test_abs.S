/*
 * ABS and ABS_S: a = |b|
 *
 * ABS.F sets Z for a zero result, N and V for 0x80000000 (it has no
 * positive counterpart) and C to bit 31 of the source.
 */

#include "macros.inc"

    test_begin

    /* abs b, c */
    test_rr abs, r0, r1, 10, F_ZNCV, 10, F_ZNCV
    test_rr abs, r0, r1, 0xfffffff6, F_ZNCV, 10, F_ZNCV
    test_rr abs, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr abs, r0, r1, 0xffffffff, F_ZNCV, 1, F_ZNCV
    test_rr abs, r0, r1, 0x7fffffff, F_ZNCV, 0x7fffffff, F_ZNCV
    test_rr abs, r0, r1, 0x80000001, F_ZNCV, 0x7fffffff, F_ZNCV
    test_rr abs, r0, r1, 0x80000000, F_ZNCV, 0x80000000, F_ZNCV
    test_rr abs, r1, r1, 0xfffffffb, F_ZNCV, 5, F_ZNCV

    /* abs b, u6 and abs b, limm */
    test_ri abs, r0, 63, F_ZNCV, 63, F_ZNCV
    test_ri abs, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri abs, r0, 0x80000000, F_ZNCV, 0x80000000, F_ZNCV
    test_ri abs, r0, 0xfffffffe, F_ZNCV, 2, F_ZNCV

    /* abs.f */
    test_rr abs.f, r0, r1, 5, F_ZNCV, 5, 0
    test_rr abs.f, r0, r1, 0, F_ZNCV, 0, F_Z
    test_rr abs.f, r0, r1, 0xffffffff, F_ZNCV, 1, F_C
    test_rr abs.f, r0, r1, 0xfffffffb, F_ZNCV, 5, F_C
    test_rr abs.f, r0, r1, 0x7fffffff, F_ZNCV, 0x7fffffff, 0
    test_rr abs.f, r0, r1, 0x80000000, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr abs.f, r0, r1, 0x80000001, F_ZNCV, 0x7fffffff, F_C
    test_ri abs.f, r0, 0xfffffffe, F_ZNCV, 2, F_C
    test_ri abs.f, r0, 0x80000000, F_ZNCV, 0x80000000, F_N | F_C | F_V

    /* abs_s b, c */
    test_rr abs_s, r0, r1, 0xfffffff9, F_ZNCV, 7, F_ZNCV
    test_rr abs_s, r0, r1, 100, F_ZNCV, 100, F_ZNCV
    test_rr abs_s, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr abs_s, r0, r1, 0x80000000, F_ZNCV, 0x80000000, F_ZNCV
    test_rr abs_s, r13, r14, 0xfffffffe, F_ZNCV, 2, F_ZNCV

    test_end
