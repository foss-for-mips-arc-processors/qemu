/*
 * BTST and BTST_S: set Z and N for b & (1 << (c & 31))
 */

#include "macros.inc"

    test_begin

    /* btst b, c */
    test_cmp_rr btst, r1, r2, 1, 0, F_ZNCV, F_C | F_V
    test_cmp_rr btst, r1, r2, 2, 0, F_ZNCV, F_Z | F_C | F_V
    test_cmp_rr btst, r1, r2, 0x80000000, 31, F_ZNCV, F_N | F_C | F_V
    test_cmp_rr btst, r1, r2, 0x7fffffff, 31, F_ZNCV, F_Z | F_C | F_V
    test_cmp_rr btst, r1, r2, 0xffffffff, 30, F_ZNCV, F_C | F_V
    test_cmp_rr btst, r1, r2, 1, 32, F_ZNCV, F_C | F_V
    test_cmp_rr btst, r1, r2, 0x80000000, 63, F_ZNCV, F_N | F_C | F_V
    test_cmp_rr btst, r1, r2, 0x10, 0xffffff04, F_ZNCV, F_C | F_V
    test_cmp_rr btst, r1, r2, 0x80000000, 31, 0, F_N

    /* btst b, u6 */
    test_cmp_ri btst, r1, 5, 0x20, F_ZNCV, F_C | F_V
    test_cmp_ri btst, r1, 32, 0x55, F_ZNCV, F_C | F_V
    test_cmp_ri btst, r1, 63, 0x80000000, F_ZNCV, F_N | F_C | F_V
    test_cmp_ri btst, r1, 31, 0x7fffffff, F_ZNCV, F_Z | F_C | F_V

    /* btst b, s12 */
    test_cmp_ri btst, r1, -1, 0x80000000, F_ZNCV, F_N | F_C | F_V
    test_cmp_ri btst, r1, -2048, 1, F_ZNCV, F_C | F_V
    test_cmp_ri btst, r1, 2047, 0x7fffffff, F_ZNCV, F_Z | F_C | F_V

    /* btst b, limm and btst limm, c */
    test_cmp_ri btst, r1, 0x12345678, 0x01000000, F_ZNCV, F_C | F_V
    test_cmp_ri btst, r1, 0x12345678, 0xfeffffff, F_ZNCV, F_Z | F_C | F_V
    test_cmp_ir btst, 0xcafebabe, r2, 0, F_ZNCV, F_Z | F_C | F_V
    test_cmp_ir btst, 0xcafebabe, r2, 31, F_ZNCV, F_N | F_C | F_V

    /* btst.cc b, c and btst.cc b, u6 */
    test_cmp_rr btst.eq, r1, r2, 1, 0, F_Z, 0
    test_cmp_rr btst.eq, r1, r2, 0xffffffff, 0, F_N | F_C, F_N | F_C
    test_cmp_rr btst.ne, r1, r2, 0x80000000, 31, F_Z, F_Z
    test_cmp_ri btst.ne, r1, 31, 0x80000000, 0, F_N
    test_cmp_ri btst.cs, r1, 31, 0x80000000, F_C, F_N | F_C
    test_cmp_ri btst.cc, r1, 0, 0, F_N | F_C, F_N | F_C

    /* btst_s b, u5 */
    test_cmp_ri btst_s, r0, 0, 1, F_ZNCV, F_C | F_V
    test_cmp_ri btst_s, r0, 0, 0, F_ZNCV, F_Z | F_C | F_V
    test_cmp_ri btst_s, r3, 31, 0x80000000, F_ZNCV, F_N | F_C | F_V
    test_cmp_ri btst_s, r3, 31, 0x7fffffff, F_ZNCV, F_Z | F_C | F_V
    test_cmp_ri btst_s, r2, 30, 0xffffffff, F_ZNCV, F_C | F_V
    test_cmp_ri btst_s, r12, 16, 0xaaaaaaaa, F_ZNCV, F_Z | F_C | F_V
    test_cmp_ri btst_s, r13, 15, 0xaaaaaaaa, F_ZNCV, F_C | F_V
    test_cmp_ri btst_s, r1, 31, 0xaaaaaaaa, 0, F_N

    test_end
