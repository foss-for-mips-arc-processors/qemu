/*
 * BSET and BSET_S: a = b | (1 << (c & 31))
 */

#include "macros.inc"

    test_begin

    /* bset a, b, c */
    test_rrr bset, r0, r1, r2, 0, 0, F_ZNCV, 1, F_ZNCV
    test_rrr bset, r0, r1, r2, 0, 31, F_ZNCV, 0x80000000, F_ZNCV
    test_rrr bset, r0, r1, r2, 0x80000000, 31, F_ZNCV, 0x80000000, F_ZNCV
    test_rrr bset, r0, r1, r2, 0, 33, F_ZNCV, 2, F_ZNCV

    /* bset a, b, u6 */
    test_rri bset, r0, r1, 4, 0, F_ZNCV, 0x10, F_ZNCV
    test_rri bset, r0, r1, 63, 0, F_ZNCV, 0x80000000, F_ZNCV

    /* bset b, b, s12 */
    test_rri bset, r1, r1, 100, 0, F_ZNCV, 0x10, F_ZNCV
    test_rri bset, r1, r1, -1, 0, F_ZNCV, 0x80000000, F_ZNCV

    /* bset a, b, limm and bset a, limm, c */
    test_rri bset, r0, r1, 0x12345678, 0, F_ZNCV, 0x01000000, F_ZNCV
    test_rir bset, r0, 0x12345600, r2, 0, F_ZNCV, 0x12345601, F_ZNCV

    /* bset.f */
    test_rri bset.f, r0, r1, 4, 0, F_ZNCV, 0x10, F_C | F_V
    test_rri bset.f, r0, r1, 31, 0, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rri bset.f, r0, r1, 0, 0xffffffff, F_ZNCV, 0xffffffff, \
             F_N | F_C | F_V
    test_rri bset.f, r0, r1, 4, 0, F_Z, 0x10, 0

    /* bset.cc b, b, u6 and bset.cc b, b, limm */
    test_rri bset.eq, r0, r0, 4, 0, F_Z, 0x10, F_Z
    test_rri bset.eq, r0, r0, 4, 0, 0, 0, 0
    test_rri bset.ne, r0, r0, 0x12345678, 0, 0, 0x01000000, 0
    test_rri bset.ne, r0, r0, 0x12345678, 0, F_Z, 0, F_Z

    /* bset_s b, b, u5 */
    test_rri bset_s, r0, r0, 0, 0, F_ZNCV, 1, F_ZNCV
    test_rri bset_s, r1, r1, 31, 0, F_ZNCV, 0x80000000, F_ZNCV
    test_rri bset_s, r12, r12, 16, 0, F_ZNCV, 0x10000, F_ZNCV

    test_end
