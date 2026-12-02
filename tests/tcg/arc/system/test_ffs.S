/*
 * FFS: a = index of the lowest set bit of b, 31 if b is zero
 */

#include "macros.inc"

    test_begin

    /* ffs b, c: a single bit */
    test_rr ffs, r0, r1, 0x00000001, F_ZNCV, 0, F_ZNCV
    test_rr ffs, r0, r1, 0x00000002, F_ZNCV, 1, F_ZNCV
    test_rr ffs, r0, r1, 0x00000004, F_ZNCV, 2, F_ZNCV
    test_rr ffs, r0, r1, 0x00000080, F_ZNCV, 7, F_ZNCV
    test_rr ffs, r0, r1, 0x00000100, F_ZNCV, 8, F_ZNCV
    test_rr ffs, r0, r1, 0x00008000, F_ZNCV, 15, F_ZNCV
    test_rr ffs, r0, r1, 0x00010000, F_ZNCV, 16, F_ZNCV
    test_rr ffs, r0, r1, 0x00800000, F_ZNCV, 23, F_ZNCV
    test_rr ffs, r0, r1, 0x01000000, F_ZNCV, 24, F_ZNCV
    test_rr ffs, r0, r1, 0x40000000, F_ZNCV, 30, F_ZNCV
    test_rr ffs, r0, r1, 0x80000000, F_ZNCV, 31, F_ZNCV

    /* ffs b, c: many bits */
    test_rr ffs, r0, r1, 0xffffffff, F_ZNCV, 0, F_ZNCV
    test_rr ffs, r0, r1, 0xfffffffe, F_ZNCV, 1, F_ZNCV
    test_rr ffs, r0, r1, 0xffffff00, F_ZNCV, 8, F_ZNCV
    test_rr ffs, r0, r1, 0xffff0000, F_ZNCV, 16, F_ZNCV
    test_rr ffs, r0, r1, 0xc0000000, F_ZNCV, 30, F_ZNCV
    test_rr ffs, r0, r1, 0xdeadbeef, F_ZNCV, 0, F_ZNCV
    test_rr ffs, r0, r1, 0x12345670, F_ZNCV, 4, F_ZNCV
    test_rr ffs, r0, r1, 0x80000010, F_ZNCV, 4, F_ZNCV
    test_rr ffs, r0, r1, 0, F_ZNCV, 31, F_ZNCV
    test_rr ffs, r1, r1, 0xc0000000, F_ZNCV, 30, F_ZNCV

    /* ffs b, u6 */
    test_ri ffs, r0, 0, F_ZNCV, 31, F_ZNCV
    test_ri ffs, r0, 1, F_ZNCV, 0, F_ZNCV
    test_ri ffs, r0, 2, F_ZNCV, 1, F_ZNCV
    test_ri ffs, r0, 3, F_ZNCV, 0, F_ZNCV
    test_ri ffs, r0, 32, F_ZNCV, 5, F_ZNCV
    test_ri ffs, r0, 63, F_ZNCV, 0, F_ZNCV

    /* ffs b, limm */
    test_ri ffs, r0, 0xdeadbeef, F_ZNCV, 0, F_ZNCV
    test_ri ffs, r0, 0x80000000, F_ZNCV, 31, F_ZNCV
    test_ri ffs, r0, 0x00010000, F_ZNCV, 16, F_ZNCV
    test_ri ffs, r0, 0x12345670, F_ZNCV, 4, F_ZNCV

    /* ffs.f */
    test_rr ffs.f, r0, r1, 0, F_ZNCV, 31, F_Z | F_C | F_V
    test_rr ffs.f, r0, r1, 0x80000000, F_ZNCV, 31, F_N | F_C | F_V
    test_rr ffs.f, r0, r1, 0xffffffff, F_ZNCV, 0, F_N | F_C | F_V
    test_rr ffs.f, r0, r1, 1, F_ZNCV, 0, F_C | F_V
    test_rr ffs.f, r0, r1, 0x80000000, 0, 31, F_N
    test_ri ffs.f, r0, 0, F_V, 31, F_Z | F_V
    test_ri ffs.f, r0, 0xdeadbeef, F_C, 0, F_N | F_C

    test_end
