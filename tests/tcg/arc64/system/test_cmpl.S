/*
 * CMPL: set flags for b - c, as a 64-bit subtraction
 */

#include "macros64.inc"

    test_begin

    /* cmpl b, c */
    testl_cmp_rr cmpl, r1, r2, 5, 5, F_ZNCV, F_Z
    testl_cmp_rr cmpl, r1, r2, 5, 3, F_ZNCV, 0
    testl_cmp_rr cmpl, r1, r2, 3, 5, F_ZNCV, F_N | F_C
    testl_cmp_rr cmpl, r1, r2, 0, 0, F_ZNCV, F_Z
    testl_cmp_rr cmpl, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, F_N
    testl_cmp_rr cmpl, r1, r2, 0x200000000, 0x100000000, F_ZNCV, 0
    testl_cmp_rr cmpl, r1, r2, 0x100000000, 0x200000000, F_ZNCV, F_N | F_C
    testl_cmp_rr cmpl, r1, r2, 0x100000005, 0x200000005, F_ZNCV, F_N | F_C
    testl_cmp_rr cmpl, r1, r2, 0x100000000, 0, F_ZNCV, 0
    testl_cmp_rr cmpl, r1, r2, 0, 0x100000000, F_ZNCV, F_N | F_C
    testl_cmp_rr cmpl, r1, r2, 0xffffffff, 0x100000000, F_ZNCV, F_N | F_C
    testl_cmp_rr cmpl, r1, r2, 0x100000000, 0xffffffff, F_ZNCV, 0
    testl_cmp_rr cmpl, r1, r2, 0x123456789abcdef0, 0x123456789abcdef0, F_ZNCV, \
             F_Z
    testl_cmp_rr cmpl, r1, r2, 0xdeadbeefcafebabe, 0xeadbeefcafebabe, F_ZNCV, \
             F_N
    testl_cmp_rr cmpl, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, F_ZNCV, \
             F_N | F_C | F_V
    testl_cmp_rr cmpl, r1, r2, 0xffffffffffffffff, 0x7fffffffffffffff, F_ZNCV, \
             F_N
    testl_cmp_rr cmpl, r1, r2, 0x8000000000000000, 1, F_ZNCV, F_V
    testl_cmp_rr cmpl, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, F_ZNCV, \
             F_V
    testl_cmp_rr cmpl, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, F_ZNCV, \
             F_N | F_C | F_V
    testl_cmp_rr cmpl, r1, r2, 0x8000000000000000, 0x8000000000000000, F_ZNCV, \
             F_Z
    testl_cmp_rr cmpl, r1, r2, 0x8000000000000000, 0, F_ZNCV, F_N
    testl_cmp_rr cmpl, r1, r2, 0, 0x8000000000000000, F_ZNCV, F_N | F_C | F_V
    testl_cmp_rr cmpl, r1, r2, 0xffffffffffffffff, 0x8000000000000000, F_ZNCV, \
             0
    testl_cmp_rr cmpl, r1, r2, 0x8000000000000000, 0xffffffffffffffff, F_ZNCV, \
             F_N | F_C
    testl_cmp_rr cmpl, r1, r2, 5, 5, 0, F_Z
    testl_cmp_rr cmpl, r1, r2, 3, 5, 0, F_N | F_C
    testl_cmp_rr cmpl, r1, r2, 0x100000000, 0, 0, 0

    /* cmpl b, u6 */
    testl_cmp_ri cmpl, r1, 63, 63, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, 5, 10, F_ZNCV, 0
    testl_cmp_ri cmpl, r1, 10, 5, F_ZNCV, F_N | F_C
    testl_cmp_ri cmpl, r1, 5, 0x100000005, F_ZNCV, 0
    testl_cmp_ri cmpl, r1, 0, 0x100000000, F_ZNCV, 0
    testl_cmp_ri cmpl, r1, 63, 0x8000000000000000, F_ZNCV, F_V
    testl_cmp_ri cmpl, r1, 63, 0xffffffffffffffff, F_ZNCV, F_N
    testl_cmp_ri cmpl, r1, 0, 0, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, 63, 0x7fffffffffffffff, F_ZNCV, 0

    /* cmpl b, s12 */
    testl_cmp_ri cmpl, r1, 100, 100, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, 1000, 1000, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, -100, 100, F_ZNCV, F_C
    testl_cmp_ri cmpl, r1, -100, 0xffffffffffffff9c, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, -1, 0xffffffff, F_ZNCV, F_C
    testl_cmp_ri cmpl, r1, -2048, 0, F_ZNCV, F_C
    testl_cmp_ri cmpl, r1, -1, 0x8000000000000000, F_ZNCV, F_N | F_C
    testl_cmp_ri cmpl, r1, -1, 0x7fffffffffffffff, F_ZNCV, F_N | F_C | F_V
    testl_cmp_ri cmpl, r1, 2047, 0x8000000000000000, F_ZNCV, F_V
    testl_cmp_ri cmpl, r1, 1000, 0x1000003e8, F_ZNCV, 0
    testl_cmp_ri cmpl, r1, -1, 0xffffffffffffffff, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, 2047, 0xffffffff, F_ZNCV, 0

    /* cmpl b, limm: from 0x80000000 up the limm is zero-extended */
    testl_cmp_ri cmpl, r1, 0x80000000, 0x80000000, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, 0xffffffff, 0xffffffff, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, F_N
    testl_cmp_ri cmpl, r1, 0x80000000, 0x180000000, F_ZNCV, 0
    testl_cmp_ri cmpl, r1, 0x12345678, 0x112345678, F_ZNCV, 0
    testl_cmp_ri cmpl, r1, 0x7fffffff, 0x7fffffffffffffff, F_ZNCV, 0
    testl_cmp_ri cmpl, r1, 0x7fffffff, 0x8000000000000000, F_ZNCV, F_V
    testl_cmp_ri cmpl, r1, 0x12345678, 0x12345678, F_ZNCV, F_Z

    /* cmpl b, limm: negative values are sign-extended */
    testl_cmp_ri cmpl, r1, -100000, 0xfffffffffffe7960, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, -0x80000000, 0xffffffff80000000, F_ZNCV, F_Z
    testl_cmp_ri cmpl, r1, -0x80000000, 0x80000000, F_ZNCV, F_C
    testl_cmp_ri cmpl, r1, -100000, 0xfffe7960, F_ZNCV, F_C
    testl_cmp_ri cmpl, r1, -2049, 0x8000000000000000, F_ZNCV, F_N | F_C
    testl_cmp_ri cmpl, r1, -0x80000000, 0, F_ZNCV, F_C

    /* cmpl limm, c */
    testl_cmp_ir cmpl, 0x12345678, r2, 0x12345678, F_ZNCV, F_Z
    testl_cmp_ir cmpl, 0x12345678, r2, 0x112345678, F_ZNCV, F_N | F_C
    testl_cmp_ir cmpl, 0x80000000, r2, 0x80000000, F_ZNCV, F_Z
    testl_cmp_ir cmpl, 0xffffffff, r2, 0xffffffffffffffff, F_ZNCV, F_C
    testl_cmp_ir cmpl, 0xffffffff, r2, 0xffffffff, F_ZNCV, F_Z
    testl_cmp_ir cmpl, -100000, r2, 0xfffffffffffe7960, F_ZNCV, F_Z
    testl_cmp_ir cmpl, -100000, r2, 0xfffe7960, F_ZNCV, F_N
    testl_cmp_ir cmpl, -0x80000000, r2, 0x80000000, F_ZNCV, F_N
    testl_cmp_ir cmpl, 0x80000000, r2, 0x8000000000000000, F_ZNCV, \
             F_N | F_C | F_V
    testl_cmp_ir cmpl, 1, r2, 0x8000000000000000, F_ZNCV, F_N | F_C | F_V

    /* cmpl.cc b, c */
    testl_cmp_rr cmpl.eq, r1, r2, 0x100000005, 5, F_Z, 0
    testl_cmp_rr cmpl.eq, r1, r2, 0x100000005, 5, F_N, F_N
    testl_cmp_rr cmpl.ne, r1, r2, 5, 0x100000005, F_N, F_N | F_C
    testl_cmp_rr cmpl.ne, r1, r2, 5, 0x100000005, F_Z | F_N, F_Z | F_N
    testl_cmp_rr cmpl.mi, r1, r2, 0x8000000000000000, 1, F_N | F_C, F_V
    testl_cmp_rr cmpl.mi, r1, r2, 0x8000000000000000, 1, F_C, F_C
    testl_cmp_rr cmpl.cs, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_C | F_V, F_N | F_C | F_V
    testl_cmp_rr cmpl.cs, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, F_V, \
             F_V
    testl_cmp_rr cmpl.vs, r1, r2, 7, 7, F_Z | F_N | F_V, F_Z
    testl_cmp_rr cmpl.vs, r1, r2, 7, 7, F_Z | F_C, F_Z | F_C
    testl_cmp_rr cmpl.gt, r1, r2, 0xffffffffffffffff, 0x8000000000000000, \
             F_N | F_C | F_V, 0
    testl_cmp_rr cmpl.gt, r1, r2, 0xffffffffffffffff, 0x8000000000000000, \
             F_Z | F_V, F_Z | F_V
    testl_cmp_rr cmpl.hi, r1, r2, 0x100000005, 5, F_N, 0
    testl_cmp_rr cmpl.hi, r1, r2, 0x100000005, 5, F_C | F_V, F_C | F_V
    testl_cmp_rr cmpl.lt, r1, r2, 5, 0x100000005, F_N, F_N | F_C
    testl_cmp_rr cmpl.lt, r1, r2, 5, 0x100000005, F_ZNCV, F_ZNCV

    test_end
