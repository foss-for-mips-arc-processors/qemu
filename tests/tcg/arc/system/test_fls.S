/*
 * FLS: a = index of the highest set bit of b, 0 if b is zero
 */

#include "macros.inc"

    test_begin

    /* fls b, c: a single bit */
    test_rr fls, r0, r1, 0x00000001, F_ZNCV, 0, F_ZNCV
    test_rr fls, r0, r1, 0x00000002, F_ZNCV, 1, F_ZNCV
    test_rr fls, r0, r1, 0x00000004, F_ZNCV, 2, F_ZNCV
    test_rr fls, r0, r1, 0x00000080, F_ZNCV, 7, F_ZNCV
    test_rr fls, r0, r1, 0x00000100, F_ZNCV, 8, F_ZNCV
    test_rr fls, r0, r1, 0x00008000, F_ZNCV, 15, F_ZNCV
    test_rr fls, r0, r1, 0x00010000, F_ZNCV, 16, F_ZNCV
    test_rr fls, r0, r1, 0x00800000, F_ZNCV, 23, F_ZNCV
    test_rr fls, r0, r1, 0x01000000, F_ZNCV, 24, F_ZNCV
    test_rr fls, r0, r1, 0x40000000, F_ZNCV, 30, F_ZNCV
    test_rr fls, r0, r1, 0x80000000, F_ZNCV, 31, F_ZNCV

    /* fls b, c: many bits */
    test_rr fls, r0, r1, 0xffffffff, F_ZNCV, 31, F_ZNCV
    test_rr fls, r0, r1, 0x7fffffff, F_ZNCV, 30, F_ZNCV
    test_rr fls, r0, r1, 0x3fffffff, F_ZNCV, 29, F_ZNCV
    test_rr fls, r0, r1, 0x00ffffff, F_ZNCV, 23, F_ZNCV
    test_rr fls, r0, r1, 0x0000ffff, F_ZNCV, 15, F_ZNCV
    test_rr fls, r0, r1, 0x80000001, F_ZNCV, 31, F_ZNCV
    test_rr fls, r0, r1, 0xdeadbeef, F_ZNCV, 31, F_ZNCV
    test_rr fls, r0, r1, 0x12345670, F_ZNCV, 28, F_ZNCV
    test_rr fls, r0, r1, 0x00400000, F_ZNCV, 22, F_ZNCV
    test_rr fls, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr fls, r1, r1, 0x00010000, F_ZNCV, 16, F_ZNCV

    /* fls b, u6 */
    test_ri fls, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri fls, r0, 1, F_ZNCV, 0, F_ZNCV
    test_ri fls, r0, 3, F_ZNCV, 1, F_ZNCV
    test_ri fls, r0, 7, F_ZNCV, 2, F_ZNCV
    test_ri fls, r0, 32, F_ZNCV, 5, F_ZNCV
    test_ri fls, r0, 63, F_ZNCV, 5, F_ZNCV

    /* fls b, limm */
    test_ri fls, r0, 0xdeadbeef, F_ZNCV, 31, F_ZNCV
    test_ri fls, r0, 0x00010000, F_ZNCV, 16, F_ZNCV
    test_ri fls, r0, 0x12345670, F_ZNCV, 28, F_ZNCV
    test_ri fls, r0, 0x7fffffff, F_ZNCV, 30, F_ZNCV

    /* fls.f */
    test_rr fls.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr fls.f, r0, r1, 0x80000000, F_ZNCV, 31, F_N | F_C | F_V
    test_rr fls.f, r0, r1, 0xffffffff, F_ZNCV, 31, F_N | F_C | F_V
    test_rr fls.f, r0, r1, 1, F_ZNCV, 0, F_C | F_V
    test_rr fls.f, r0, r1, 0x80000000, 0, 31, F_N
    test_ri fls.f, r0, 0, F_V, 0, F_Z | F_V
    test_ri fls.f, r0, 32, F_V, 5, F_V
    test_ri fls.f, r0, 0xdeadbeef, F_C, 31, F_N | F_C

    test_end
