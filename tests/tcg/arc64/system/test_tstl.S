/*
 * TSTL: set Z and N for b & c, as a 64-bit AND
 */

#include "macros64.inc"

    test_begin

    /* tstl b, c */
    testl_cmp_rr tstl, r1, r2, 255, 15, F_ZNCV, F_C | F_V
    testl_cmp_rr tstl, r1, r2, 240, 15, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0x8000000000000000, 0x8000000000000000, F_ZNCV, \
             F_N | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0, 0xffffffffffffffff, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0x100000000, 0x100000000, F_ZNCV, F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0x100000000, 0xffffffff, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0xffffffff, 0x100000000, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, F_ZNCV, \
             F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0xffffffffffffffff, 0xffffffffffffffff, F_ZNCV, \
             F_N | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0x8000000000000001, 1, F_ZNCV, F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0xf0f0f0f0f0f0f0f0, 0xf0f0f0f0f0f0f0f, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0xaaaaaaaaaaaaaaaa, 0x5555555555555555, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0xaaaaaaaaaaaaaaaa, 0xaaaaaaaaaaaaaaaa, F_ZNCV, \
             F_N | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 0x100000000, 0x8000000000000000, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_rr tstl, r1, r2, 255, 15, 0, 0
    testl_cmp_rr tstl, r1, r2, 0x8000000000000000, 0x8000000000000000, 0, F_N
    testl_cmp_rr tstl, r1, r2, 0x100000000, 0x8000000000000000, 0, F_Z
    testl_cmp_rr tstl, r1, r2, 0x100000000, 0x100000000, 0, 0

    /* tstl b, u6 */
    testl_cmp_ri tstl, r1, 8, 0x100000008, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, 63, 0x100000000, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri tstl, r1, 1, 0x12345670, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri tstl, r1, 63, 0xffffffffffffffff, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, 63, 0x8000000000000000, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri tstl, r1, 1, 0x7fffffffffffffff, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, 63, 0xffffffffffffffff, 0, 0

    /* tstl b, s12 */
    testl_cmp_ri tstl, r1, -1, 0x8000000000000000, F_ZNCV, F_N | F_C | F_V
    testl_cmp_ri tstl, r1, -1, 0x100000000, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, 1024, 1023, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri tstl, r1, 1024, 0x100000000, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri tstl, r1, 1024, 0x8000000000000400, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, -100, 0xffffffffffffffff, F_ZNCV, F_N | F_C | F_V
    testl_cmp_ri tstl, r1, -2048, 0xffffffff, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, -2048, 2047, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri tstl, r1, -1, 0x7fffffffffffffff, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, -1, 0x8000000000000000, 0, F_N

    /* tstl b, limm: from 0x80000000 up the limm is zero-extended */
    testl_cmp_ri tstl, r1, 0x80000000, 0x8000000000000000, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_ri tstl, r1, 0x80000000, 0xffffffff80000000, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, 0xffffffff, 0xffffffff00000000, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_ri tstl, r1, 0x80000000, 0x180000000, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, 0x12345678, 0x100000000, F_ZNCV, F_Z | F_C | F_V
    testl_cmp_ri tstl, r1, 0x12345678, 0x12345678, F_ZNCV, F_C | F_V

    /* tstl b, limm: negative values are sign-extended */
    testl_cmp_ri tstl, r1, -0x80000000, 0x8000000000000000, F_ZNCV, \
             F_N | F_C | F_V
    testl_cmp_ri tstl, r1, -0x80000000, 0x80000000, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, -0x80000000, 0x7fffffff00000000, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, -100000, 0x100000000, F_ZNCV, F_C | F_V
    testl_cmp_ri tstl, r1, -100000, 0x8000000000000000, F_ZNCV, \
             F_N | F_C | F_V

    /* tstl.cc b, c */
    testl_cmp_rr tstl.eq, r1, r2, 240, 15, F_Z | F_N, F_Z
    testl_cmp_rr tstl.eq, r1, r2, 240, 15, 0, 0
    testl_cmp_rr tstl.ne, r1, r2, 255, 15, F_N | F_C, F_C
    testl_cmp_rr tstl.ne, r1, r2, 255, 15, F_Z | F_N, F_Z | F_N
    testl_cmp_rr tstl.mi, r1, r2, 0x8000000000000000, 0x8000000000000000, \
             F_Z | F_N | F_V, F_N | F_V
    testl_cmp_rr tstl.mi, r1, r2, 0x8000000000000000, 0x8000000000000000, F_C, \
             F_C
    testl_cmp_rr tstl.pl, r1, r2, 0x100000000, 0x100000000, F_Z | F_C | F_V, \
             F_C | F_V
    testl_cmp_rr tstl.pl, r1, r2, 0x100000000, 0x100000000, F_N | F_V, \
             F_N | F_V
    testl_cmp_rr tstl.cs, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_N | F_C | F_V, F_C | F_V
    testl_cmp_rr tstl.cs, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_N | F_V, F_N | F_V
    testl_cmp_rr tstl.vs, r1, r2, 0x100000000, 0xffffffff, F_ZNCV, \
             F_Z | F_C | F_V
    testl_cmp_rr tstl.vs, r1, r2, 0x100000000, 0xffffffff, F_Z | F_N | F_C, \
             F_Z | F_N | F_C

    test_end
