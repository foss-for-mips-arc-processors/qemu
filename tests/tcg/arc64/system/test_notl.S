/*
 * NOTL: a = ~c
 */

#include "macros64.inc"

    test_begin

    /* notl b, c */
    testl_rr  notl, r0, r1, 0x0, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr  notl, r0, r1, 0xffffffffffffffff, F_ZNCV, 0x0, F_ZNCV
    testl_rr  notl, r0, r1, 0x00000000ffffffff, F_ZNCV, \
             0xffffffff00000000, F_ZNCV
    testl_rr  notl, r0, r1, 0xffffffff00000000, F_ZNCV, \
             0x00000000ffffffff, F_ZNCV
    testl_rr  notl, r0, r1, 0x123456789abcdef0, F_ZNCV, \
             0xedcba9876543210f, F_ZNCV
    testl_rr  notl, r0, r1, 0x8000000000000000, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV
    testl_rr  notl, r0, r1, 0x7fffffffffffffff, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rr  notl, r0, r1, 0x0000000100000000, F_ZNCV, \
             0xfffffffeffffffff, F_ZNCV
    testl_rr  notl, r1, r1, 0x123456789abcdef0, F_ZNCV, \
             0xedcba9876543210f, F_ZNCV
    testl_rr  notl, r13, r14, 0xcafebabedeadbeef, F_ZNCV, \
             0x3501454121524110, F_ZNCV

    /* notl b, u6 */
    testl_ri  notl, r0, 0, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_ri  notl, r0, 1, F_ZNCV, 0xfffffffffffffffe, F_ZNCV
    testl_ri  notl, r0, 63, F_ZNCV, 0xffffffffffffffc0, F_ZNCV

    /* notl b, limm: limm is sign-extended for -0x80000000..0x7fffffff */
    testl_ri  notl, r0, -1, F_ZNCV, 0x0, F_ZNCV
    testl_ri  notl, r0, -305419896, F_ZNCV, 0x12345677, F_ZNCV
    testl_ri  notl, r0, 0x12345678, F_ZNCV, 0xffffffffedcba987, F_ZNCV
    testl_ri  notl, r0, 0x64, F_ZNCV, 0xffffffffffffff9b, F_ZNCV
    testl_ri  notl, r0, -100, F_ZNCV, 0x63, F_ZNCV
    testl_ri  notl, r0, 0x7fffffff, F_ZNCV, 0xffffffff80000000, F_ZNCV
    testl_ri  notl, r0, -2147483648, F_ZNCV, 0x7fffffff, F_ZNCV

    /* limm is zero-extended for 0x80000000..0xffffffff */
    testl_ri  notl, r0, 0xcafebabe, F_ZNCV, 0xffffffff35014541, F_ZNCV
    testl_ri  notl, r0, 0x80000000, F_ZNCV, 0xffffffff7fffffff, F_ZNCV
    testl_ri  notl, r0, 0xffffffff, F_ZNCV, 0xffffffff00000000, F_ZNCV

    /* notl.f */
    testl_rr  notl.f, r0, r1, 0xffffffffffffffff, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rr  notl.f, r0, r1, 0x00000000ffffffff, F_ZNCV, \
             0xffffffff00000000, F_N | F_C | F_V
    testl_rr  notl.f, r0, r1, 0xffffffff00000000, F_ZNCV, \
             0x00000000ffffffff, F_C | F_V
    testl_rr  notl.f, r0, r1, 0x7fffffffffffffff, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V
    testl_rr  notl.f, r0, r1, 0x8000000000000000, F_ZNCV, \
             0x7fffffffffffffff, F_C | F_V
    testl_rr  notl.f, r0, r1, 0x00000000ffffffff, 0, 0xffffffff00000000, F_N
    testl_rr  notl.f, r0, r1, 0xffffffff00000000, 0, 0x00000000ffffffff, 0
    testl_rr  notl.f, r0, r1, 0x7fffffffffffffff, 0, 0x8000000000000000, F_N
    testl_rr  notl.f, r0, r1, 0xffffffffffffffff, F_C, 0x0, F_Z | F_C
    testl_rr  notl.f, r0, r1, 0x8000000000000000, F_V, 0x7fffffffffffffff, F_V
    testl_rr  notl.f, r0, r1, 0x0000000080000000, F_N, 0xffffffff7fffffff, F_N
    testl_rr  notl.f, r1, r1, 0xffffffffffffffff, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_ri  notl.f, r0, 63, F_ZNCV, 0xffffffffffffffc0, F_N | F_C | F_V
    testl_ri  notl.f, r0, 0, 0, 0xffffffffffffffff, F_N
    testl_ri  notl.f, r0, -1, F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_ri  notl.f, r0, -1, 0, 0x0, F_Z
    testl_ri  notl.f, r0, 0xffffffff, F_ZNCV, \
             0xffffffff00000000, F_N | F_C | F_V
    testl_ri  notl.f, r0, 0x12345678, 0, 0xffffffffedcba987, F_N

    test_end
