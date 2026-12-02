/*
 * RCMPL: set flags for c - b, as a 64-bit subtraction
 */

#include "macros64.inc"

    test_begin

    /* rcmpl b, c */
    testl_cmp_rr rcmpl, r1, r2, 5, 5, F_ZNCV, F_Z
    testl_cmp_rr rcmpl, r1, r2, 5, 3, F_ZNCV, F_N | F_C
    testl_cmp_rr rcmpl, r1, r2, 3, 5, F_ZNCV, 0
    testl_cmp_rr rcmpl, r1, r2, 0, 0, F_ZNCV, F_Z
    testl_cmp_rr rcmpl, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, F_C
    testl_cmp_rr rcmpl, r1, r2, 0x200000000, 0x100000000, F_ZNCV, F_N | F_C
    testl_cmp_rr rcmpl, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0
    testl_cmp_rr rcmpl, r1, r2, 0x100000005, 0x200000005, F_ZNCV, 0
    testl_cmp_rr rcmpl, r1, r2, 0x100000000, 0, F_ZNCV, F_N | F_C
    testl_cmp_rr rcmpl, r1, r2, 0, 0x100000000, F_ZNCV, 0
    testl_cmp_rr rcmpl, r1, r2, 0xffffffff, 0x100000000, F_ZNCV, 0
    testl_cmp_rr rcmpl, r1, r2, 0x100000000, 0xffffffff, F_ZNCV, F_N | F_C
    testl_cmp_rr rcmpl, r1, r2, 0x123456789abcdef0, 0x123456789abcdef0, \
             F_ZNCV, F_Z
    testl_cmp_rr rcmpl, r1, r2, 0xdeadbeefcafebabe, 0xeadbeefcafebabe, F_ZNCV, \
             F_C
    testl_cmp_rr rcmpl, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_ZNCV, F_N
    testl_cmp_rr rcmpl, r1, r2, 0xffffffffffffffff, 0x7fffffffffffffff, \
             F_ZNCV, F_N | F_C | F_V
    testl_cmp_rr rcmpl, r1, r2, 0x8000000000000000, 1, F_ZNCV, F_N | F_C | F_V
    testl_cmp_rr rcmpl, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, F_N | F_C | F_V
    testl_cmp_rr rcmpl, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, F_V
    testl_cmp_rr rcmpl, r1, r2, 0x8000000000000000, 0x8000000000000000, \
             F_ZNCV, F_Z
    testl_cmp_rr rcmpl, r1, r2, 0x8000000000000000, 0, F_ZNCV, F_N | F_C | F_V
    testl_cmp_rr rcmpl, r1, r2, 0, 0x8000000000000000, F_ZNCV, F_N
    testl_cmp_rr rcmpl, r1, r2, 0xffffffffffffffff, 0x8000000000000000, \
             F_ZNCV, F_N | F_C
    testl_cmp_rr rcmpl, r1, r2, 0x8000000000000000, 0xffffffffffffffff, \
             F_ZNCV, 0
    testl_cmp_rr rcmpl, r1, r2, 5, 5, 0, F_Z
    testl_cmp_rr rcmpl, r1, r2, 3, 5, 0, 0
    testl_cmp_rr rcmpl, r1, r2, 0x100000000, 0, 0, F_N | F_C

    /* rcmpl b, u6 */
    testl_cmp_ri rcmpl, r1, 63, 63, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, 5, 10, F_ZNCV, F_N | F_C
    testl_cmp_ri rcmpl, r1, 10, 5, F_ZNCV, 0
    testl_cmp_ri rcmpl, r1, 5, 0x100000005, F_ZNCV, F_N | F_C
    testl_cmp_ri rcmpl, r1, 0, 0x100000000, F_ZNCV, F_N | F_C
    testl_cmp_ri rcmpl, r1, 63, 0x8000000000000000, F_ZNCV, F_N | F_C | F_V
    testl_cmp_ri rcmpl, r1, 63, 0xffffffffffffffff, F_ZNCV, F_C
    testl_cmp_ri rcmpl, r1, 0, 0, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, 63, 0x7fffffffffffffff, F_ZNCV, F_N | F_C

    /* rcmpl b, s12 */
    testl_cmp_ri rcmpl, r1, 100, 100, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, 1000, 1000, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, -100, 100, F_ZNCV, F_N
    testl_cmp_ri rcmpl, r1, -100, 0xffffffffffffff9c, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, -1, 0xffffffff, F_ZNCV, F_N
    testl_cmp_ri rcmpl, r1, -2048, 0, F_ZNCV, F_N
    testl_cmp_ri rcmpl, r1, -1, 0x8000000000000000, F_ZNCV, 0
    testl_cmp_ri rcmpl, r1, -1, 0x7fffffffffffffff, F_ZNCV, F_N
    testl_cmp_ri rcmpl, r1, 2047, 0x8000000000000000, F_ZNCV, F_N | F_C | F_V
    testl_cmp_ri rcmpl, r1, 1000, 0x1000003e8, F_ZNCV, F_N | F_C
    testl_cmp_ri rcmpl, r1, -1, 0xffffffffffffffff, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, 2047, 0xffffffff, F_ZNCV, F_N | F_C

    /* rcmpl b, limm: from 0x80000000 up the limm is zero-extended */
    testl_cmp_ri rcmpl, r1, 0x80000000, 0x80000000, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, 0xffffffff, 0xffffffff, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, F_C
    testl_cmp_ri rcmpl, r1, 0x80000000, 0x180000000, F_ZNCV, F_N | F_C
    testl_cmp_ri rcmpl, r1, 0x12345678, 0x112345678, F_ZNCV, F_N | F_C
    testl_cmp_ri rcmpl, r1, 0x7fffffff, 0x7fffffffffffffff, F_ZNCV, F_N | F_C
    testl_cmp_ri rcmpl, r1, 0x7fffffff, 0x8000000000000000, F_ZNCV, \
             F_N | F_C | F_V
    testl_cmp_ri rcmpl, r1, 0x12345678, 0x12345678, F_ZNCV, F_Z

    /* rcmpl b, limm: negative values are sign-extended */
    testl_cmp_ri rcmpl, r1, -100000, 0xfffffffffffe7960, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, -0x80000000, 0xffffffff80000000, F_ZNCV, F_Z
    testl_cmp_ri rcmpl, r1, -0x80000000, 0x80000000, F_ZNCV, F_N
    testl_cmp_ri rcmpl, r1, -100000, 0xfffe7960, F_ZNCV, F_N
    testl_cmp_ri rcmpl, r1, -2049, 0x8000000000000000, F_ZNCV, 0
    testl_cmp_ri rcmpl, r1, -0x80000000, 0, F_ZNCV, F_N

    /* rcmpl limm, c */
    testl_cmp_ir rcmpl, 0x12345678, r2, 0x12345678, F_ZNCV, F_Z
    testl_cmp_ir rcmpl, 0x12345678, r2, 0x112345678, F_ZNCV, 0
    testl_cmp_ir rcmpl, 0x80000000, r2, 0x80000000, F_ZNCV, F_Z
    testl_cmp_ir rcmpl, 0xffffffff, r2, 0xffffffffffffffff, F_ZNCV, F_N
    testl_cmp_ir rcmpl, 0xffffffff, r2, 0xffffffff, F_ZNCV, F_Z
    testl_cmp_ir rcmpl, -100000, r2, 0xfffffffffffe7960, F_ZNCV, F_Z
    testl_cmp_ir rcmpl, -100000, r2, 0xfffe7960, F_ZNCV, F_C
    testl_cmp_ir rcmpl, -0x80000000, r2, 0x80000000, F_ZNCV, F_C
    testl_cmp_ir rcmpl, 0x80000000, r2, 0x8000000000000000, F_ZNCV, F_V
    testl_cmp_ir rcmpl, 1, r2, 0x8000000000000000, F_ZNCV, F_V

    /* rcmpl.cc b, c */
    testl_cmp_rr rcmpl.eq, r1, r2, 0x100000005, 5, F_Z, F_N | F_C
    testl_cmp_rr rcmpl.eq, r1, r2, 0x100000005, 5, 0, 0
    testl_cmp_rr rcmpl.ne, r1, r2, 5, 0x100000005, F_C, 0
    testl_cmp_rr rcmpl.ne, r1, r2, 5, 0x100000005, F_Z | F_N, F_Z | F_N
    testl_cmp_rr rcmpl.mi, r1, r2, 0x8000000000000000, 1, F_N | F_C, \
             F_N | F_C | F_V
    testl_cmp_rr rcmpl.mi, r1, r2, 0x8000000000000000, 1, F_C, F_C
    testl_cmp_rr rcmpl.cs, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_C | F_V, F_N
    testl_cmp_rr rcmpl.cs, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_Z | F_N, F_Z | F_N
    testl_cmp_rr rcmpl.vs, r1, r2, 7, 7, F_Z | F_N | F_V, F_Z
    testl_cmp_rr rcmpl.vs, r1, r2, 7, 7, F_Z | F_C, F_Z | F_C
    testl_cmp_rr rcmpl.gt, r1, r2, 0xffffffffffffffff, 0x8000000000000000, \
             F_C, F_N | F_C
    testl_cmp_rr rcmpl.gt, r1, r2, 0xffffffffffffffff, 0x8000000000000000, \
             F_Z | F_V, F_Z | F_V
    testl_cmp_rr rcmpl.hi, r1, r2, 0x100000005, 5, F_V, F_N | F_C
    testl_cmp_rr rcmpl.hi, r1, r2, 0x100000005, 5, F_Z | F_N | F_C, \
             F_Z | F_N | F_C
    testl_cmp_rr rcmpl.lt, r1, r2, 5, 0x100000005, F_Z | F_C | F_V, 0
    testl_cmp_rr rcmpl.lt, r1, r2, 5, 0x100000005, F_Z, F_Z

    test_end
