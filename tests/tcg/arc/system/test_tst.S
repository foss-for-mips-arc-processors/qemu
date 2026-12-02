/*
 * TST and TST_S: set Z and N for b & c
 *
 * All checks also verify that b and c are not changed.
 */

#include "macros.inc"

    test_begin

    /* tst b, c */
    test_cmp_rr tst, r1, r2, 0xff, 0x0f, F_ZNCV, F_C | F_V
    test_cmp_rr tst, r1, r2, 0xf0, 0x0f, F_ZNCV, F_Z | F_C | F_V
    test_cmp_rr tst, r1, r2, 0x80000000, 0x80000000, F_ZNCV, F_N | F_C | F_V
    test_cmp_rr tst, r1, r2, 0, 0xffffffff, F_ZNCV, F_Z | F_C | F_V
    test_cmp_rr tst, r1, r2, 0xff, 0x0f, 0, 0

    /* tst b, u6 */
    test_cmp_ri tst, r1, 0x08, 0x12345678, F_ZNCV, F_C | F_V
    test_cmp_ri tst, r1, 0x04, 0x12345678, F_ZNCV, F_Z | F_C | F_V
    test_cmp_ri tst, r1, 1, 0x12345670, F_ZNCV, F_Z | F_C | F_V
    test_cmp_ri tst, r1, 63, 0xff, F_ZNCV, F_C | F_V

    /* tst b, s12 */
    test_cmp_ri tst, r1, -100, 0xffffffff, F_ZNCV, F_N | F_C | F_V
    test_cmp_ri tst, r1, -1, 0x80000000, F_ZNCV, F_N | F_C | F_V
    test_cmp_ri tst, r1, 0x400, 0x3ff, F_ZNCV, F_Z | F_C | F_V

    /* tst b, limm */
    test_cmp_ri tst, r1, 0x80000000, 0xffffffff, F_ZNCV, F_N | F_C | F_V
    test_cmp_ri tst, r1, 0x12345600, 0xff, F_ZNCV, F_Z | F_C | F_V

    /* tst limm, c */
    test_cmp_ir tst, 0xffffffff, r2, 0x80000000, F_ZNCV, F_N | F_C | F_V

    /* tst.cc b, c */
    test_cmp_rr tst.eq, r1, r2, 0xff, 0x0f, F_Z, 0
    test_cmp_rr tst.eq, r1, r2, 0xf0, 0x0f, 0, 0
    test_cmp_ri tst.ne, r1, 0x80000000, 0x80000000, 0, F_N
    test_cmp_ri tst.ne, r1, 0x80000000, 0x80000000, F_Z, F_Z
    test_cmp_ri tst.cs, r1, 0x80000000, 0xff, F_N | F_C, F_Z | F_C
    test_cmp_ri tst.cs, r1, 0x80000000, 0xffffffff, 0, 0

    /* tst_s b, c */
    test_cmp_rr tst_s, r1, r2, 0xff, 0x0f, F_ZNCV, F_C | F_V
    test_cmp_rr tst_s, r12, r13, 0xf0, 0x0f, F_ZNCV, F_Z | F_C | F_V
    test_cmp_rr tst_s, r1, r2, 0x80000000, 0x80000001, 0, F_N
    test_cmp_rr tst_s, r1, r2, 0xdeadbeef, 0, F_ZNCV, F_Z | F_C | F_V
    test_cmp_rr tst_s, r12, r13, 0x80000001, 0xc0000001, F_ZNCV, \
                F_N | F_C | F_V
    test_cmp_rr tst_s, r1, r1, 0x80000000, 0x80000000, F_ZNCV, F_N | F_C | F_V
    test_cmp_rr tst_s, r1, r1, 0, 0, F_ZNCV, F_Z | F_C | F_V

    test_end
