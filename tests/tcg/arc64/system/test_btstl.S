/*
 * BTSTL: set Z and N for b & (1 << (c & 63))
 */

#include "macros64.inc"

    test_begin

    /* btstl b, c */
    testl_cmp_rr btstl, r1, r2, 0x1, 0x0, F_ZNCV, F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x2, 0x0, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x80000000, 0x1f, F_ZNCV, F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x7fffffff, 0x1f, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0xffffffffffffffff, 0x000000000000001e, \
             F_ZNCV, F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_ZNCV, F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0xffffffff, 0x20, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x0000000100000000, 0x000000000000001f, \
             F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x8000000000000000, 0x000000000000003f, \
             F_ZNCV, F_N | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x7fffffffffffffff, 0x000000000000003f, \
             F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x8000000000000000, 0x000000000000001f, \
             F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x80000000, 0x3f, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x8000000000000001, 0x0, F_ZNCV, F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x8000000000000001, 0x0000000000000040, \
             F_ZNCV, F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x8000000000000000, 0x000000000000007f, \
             F_ZNCV, F_N | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x4000000000000000, 0x000000000000007f, \
             F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x0000000000000001, 0x0000000100000000, \
             F_ZNCV, F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x0000000000000020, 0xffffffffffffffc5, \
             F_ZNCV, F_C | F_V
    testl_cmp_rr btstl, r1, r2, 0x0000010000000000, 0x8000000000000028, \
             F_ZNCV, F_C | F_V
    testl_cmp_rr btstl, r1, r1, 0x800000000000003f, 0x800000000000003f, \
             F_ZNCV, F_N | F_C | F_V
    testl_cmp_rr btstl, r13, r14, 0x8000000000000000, 0x000000000000003f, 0, \
             F_N
    testl_cmp_rr btstl, r1, r2, 0x8000000000000000, 0x000000000000001f, 0, F_Z
    testl_cmp_rr btstl, r1, r2, 0x0000000100000000, 0x0000000000000020, F_C, \
             F_C
    testl_cmp_rr btstl, r1, r2, 0x0000000100000000, 0x0000000000000021, F_V, \
             F_Z | F_V
    testl_cmp_rr btstl, r1, r2, 0x8000000000000000, 0x000000000000003f, F_Z, \
             F_N

    /* btstl b, u6 */
    testl_cmp_ri btstl, r1, 5, 0x20, F_ZNCV, F_C | F_V
    testl_cmp_ri btstl, r1, 32, 0x55, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri btstl, r1, 32, 0x0000000100000000, F_ZNCV, F_C | F_V
    testl_cmp_ri btstl, r1, 31, 0x0000000100000000, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri btstl, r1, 63, 0x8000000000000000, F_ZNCV, F_N | F_C | F_V
    testl_cmp_ri btstl, r1, 63, 0x7fffffffffffffff, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri btstl, r1, 63, 0x80000000, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri btstl, r1, 0, 0xffffffffffffffff, F_ZNCV, F_C | F_V
    testl_cmp_ri btstl, r1, 0, 0x0, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri btstl, r1, 63, 0x8000000000000000, 0, F_N
    testl_cmp_ri btstl, r1, 32, 0x0000000100000000, F_C | F_V, F_C | F_V

    /* btstl b, s12 */
    testl_cmp_ri btstl, r1, -1, 0x8000000000000000, F_ZNCV, F_N | F_C | F_V
    testl_cmp_ri btstl, r1, -1, 0x7fffffffffffffff, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri btstl, r1, -2048, 0x1, F_ZNCV, F_C | F_V
    testl_cmp_ri btstl, r1, 100, 0x10, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri btstl, r1, 2047, 0x8000000000000000, F_ZNCV, F_N | F_C | F_V
    testl_cmp_ri btstl, r1, 100, 0x0000001000000000, F_ZNCV, F_C | F_V

    /* btstl b, limm and btstl limm, c */
    testl_cmp_ri btstl, r1, 0x12345678, 0x0100000000000000, F_ZNCV, F_C | F_V
    testl_cmp_ri btstl, r1, -305419872, 0x0000000100000000, F_ZNCV, F_C | F_V
    testl_cmp_ri btstl, r1, 0xcafebabe, 0x0000000100000000, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_ri btstl, r1, 0xcafebabe, 0x4000000000000000, F_ZNCV, F_C | F_V
    testl_cmp_ri btstl, r1, 0xffffffff, 0x8000000000000000, F_ZNCV, \
             F_N | F_C | F_V
    testl_cmp_ri btstl, r1, 0x80000000, 0x1, F_ZNCV, F_C | F_V
    testl_cmp_ir btstl, 0xcafebabe, r2, 0x0, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ir btstl, 0xcafebabe, r2, 0x3f, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ir btstl, 0xcafebabe, r2, 0x1f, F_ZNCV, F_C | F_V
    testl_cmp_ir btstl, 0x12345678, r2, 0x3e, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ir btstl, 0x12345678, r2, 0x43, F_ZNCV, F_C | F_V

    /* btstl.cc b, c and btstl.cc b, u6 and btstl.cc b, limm */
    testl_cmp_rr btstl.eq, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_Z, 0
    testl_cmp_rr btstl.eq, r1, r2, 0x0000000100000000, 0x0000000000000020, 0, 0
    testl_cmp_rr btstl.eq, r1, r2, 0x0000000100000000, 0x0000000000000021, \
             F_Z | F_N, F_Z
    testl_cmp_rr btstl.ne, r1, r2, 0x8000000000000000, 0x000000000000003f, 0, \
             F_N
    testl_cmp_rr btstl.ne, r1, r2, 0x8000000000000000, 0x000000000000003f, \
             F_ZNCV, F_ZNCV
    testl_cmp_rr btstl.cs, r1, r2, 0x8000000000000000, 0x000000000000003f, \
             F_C, F_N | F_C
    testl_cmp_rr btstl.cs, r1, r2, 0x8000000000000000, 0x000000000000003f, \
             F_N | F_V, F_N | F_V
    testl_cmp_rr btstl.mi, r1, r2, 0x1, 0x0, F_N, 0
    testl_cmp_rr btstl.mi, r1, r2, 0x1, 0x0, F_Z, F_Z
    testl_cmp_ri btstl.eq, r1, 32, 0x0000000100000000, F_Z, 0
    testl_cmp_ri btstl.eq, r1, 32, 0x0000000100000000, 0, 0
    testl_cmp_ri btstl.ne, r1, 63, 0x8000000000000000, 0, F_N
    testl_cmp_ri btstl.ne, r1, 63, 0x8000000000000000, F_ZNCV, F_ZNCV
    testl_cmp_ri btstl.cs, r1, 63, 0x8000000000000000, F_C, F_N | F_C
    testl_cmp_ri btstl.eq, r1, 0x12345620, 0x0000000100000000, F_Z, 0
    testl_cmp_ri btstl.eq, r1, 0x12345620, 0x0000000100000000, 0, 0
    testl_cmp_ri btstl.vs, r1, -305419896, 0x100, F_Z | F_V, F_V
    testl_cmp_ri btstl.vs, r1, -305419896, 0x100, F_Z | F_C, F_Z | F_C

    test_end
