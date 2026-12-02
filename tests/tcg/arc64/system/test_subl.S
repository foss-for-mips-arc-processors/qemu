/*
 * SUBL, SBCL, SUB1L, SUB2L, SUB3L and SUBL_S: 64-bit subtraction,
 * a = b - c, a = b - c - C for SBCL and a = b - (c << N) for SUBNL
 */

#include "macros64.inc"

    test_begin

    /* subl a, b, c */
    testl_rrr subl, r0, r1, r2, 12, 5, F_ZNCV, 7, F_ZNCV
    testl_rrr subl, r0, r1, r2, 0x100000000, 1, F_ZNCV, 0xffffffff, F_ZNCV
    testl_rrr subl, r0, r1, r2, 0x100000005, 7, F_ZNCV, 0xfffffffe, F_ZNCV
    testl_rrr subl, r0, r1, r2, 0, 0x100000000, F_ZNCV, 0xffffffff00000000, \
             F_ZNCV
    testl_rrr subl, r0, r1, r2, 0x8000000000000000, 1, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV
    testl_rrr subl, r0, r1, r2, 0, 0xffffffffffffffff, F_ZNCV, 1, F_ZNCV
    testl_rrr subl, r0, r1, r1, 0xcafebabe12345678, 0xcafebabe12345678, \
             F_ZNCV, 0, F_ZNCV

    /* subl a, b, u6: u6 is zero-extended */
    testl_rri subl, r0, r1, 30, 100, F_ZNCV, 70, F_ZNCV
    testl_rri subl, r0, r1, 63, 0x100000000, F_ZNCV, 0xffffffc1, F_ZNCV
    testl_rri subl, r0, r1, 63, 0x8000000000000000, F_ZNCV, \
             0x7fffffffffffffc1, F_ZNCV

    /* subl b, b, s12: s12 is sign-extended */
    testl_rri subl, r1, r1, 2047, 0x100000000, F_ZNCV, 0xfffff801, F_ZNCV
    testl_rri subl, r1, r1, -1, 0x1ffffffff, F_ZNCV, 0x200000000, F_ZNCV
    testl_rri subl, r1, r1, -2048, 0x7ffffffffffff800, F_ZNCV, \
             0x8000000000000000, F_ZNCV

    /* subl a, b, limm: limm is zero-extended for 0x80000000..0xffffffff */
    testl_rri subl, r0, r1, 0x12345678, 0x1000000000, F_ZNCV, 0xfedcba988, \
             F_ZNCV
    testl_rri subl, r0, r1, 0x80000000, 0x100000000, F_ZNCV, 0x80000000, \
             F_ZNCV
    testl_rri subl, r0, r1, 0xffffffff, 0x1ffffffff, F_ZNCV, 0x100000000, \
             F_ZNCV

    /* subl a, b, limm: limm is sign-extended for -0x80000000..0x7fffffff */
    testl_rri subl, r0, r1, 0x7fffffff, 0x100000000, F_ZNCV, 0x80000001, \
             F_ZNCV
    testl_rri subl, r0, r1, -1, 0xffffffff, F_ZNCV, 0x100000000, F_ZNCV
    testl_rri subl, r0, r1, -0x80000000, 0, F_ZNCV, 0x80000000, F_ZNCV

    /* subl a, limm, c */
    testl_rir subl, r0, 0x12345600, r2, 256, F_ZNCV, 0x12345500, F_ZNCV
    testl_rir subl, r0, 0xffffffff, r2, 0x100000000, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rir subl, r0, -5, r2, 0x100000000, F_ZNCV, 0xfffffffefffffffb, \
             F_ZNCV

    /* subl.f: Z, N, C and V are for the 64-bit result, C is the borrow */
    testl_rrr subl.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    testl_rrr subl.f, r0, r1, r2, 1, 2, F_ZNCV, 0xffffffffffffffff, F_N | F_C
    testl_rrr subl.f, r0, r1, r2, 0, 1, F_ZNCV, 0xffffffffffffffff, F_N | F_C
    testl_rrr subl.f, r0, r1, r2, 0x8000000000000000, 1, F_ZNCV, \
             0x7fffffffffffffff, F_V
    testl_rrr subl.f, r0, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr subl.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 1, F_V
    testl_rrr subl.f, r0, r1, r2, 0xfffffffffffffffe, 0xffffffffffffffff, \
             F_ZNCV, 0xffffffffffffffff, F_N | F_C
    testl_rrr subl.f, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 0xffffffffffffffff, F_N | F_C | F_V

    /* subl.f: borrows and signs at bit 31 are not C, N or V */
    testl_rrr subl.f, r0, r1, r2, 0x100000000, 1, F_ZNCV, 0xffffffff, 0
    testl_rrr subl.f, r0, r1, r2, 0, 0x80000000, F_ZNCV, 0xffffffff80000000, \
             F_N | F_C

    /* subl.f: borrow only from bit 63 */
    testl_rrr subl.f, r0, r1, r2, 0x100000000, 0x100000001, F_ZNCV, \
             0xffffffffffffffff, F_N | F_C
    testl_rri subl.f, r1, r1, -5, 5, F_ZNCV, 10, F_C
    testl_rri subl.f, r0, r1, 63, 63, F_ZNCV, 0, F_Z
    testl_rri subl.f, r0, r1, 0xffffffff, 0x100000000, F_ZNCV, 1, 0
    testl_rri subl.f, r0, r1, -1, 0, F_ZNCV, 1, F_C
    testl_rir subl.f, r0, 0xffffffff, r2, 0xffffffff00000001, F_ZNCV, \
             0x1fffffffe, F_C

    /* subl.f with all flags clear */
    testl_rrr subl.f, r0, r1, r2, 5, 5, 0, 0, F_Z
    testl_rrr subl.f, r0, r1, r2, 0, 1, 0, 0xffffffffffffffff, F_N | F_C
    testl_rrr subl.f, r0, r1, r2, 0x8000000000000000, 1, 0, \
             0x7fffffffffffffff, F_V

    /* subl.cc: the destination is not changed if the condition is false */
    testl_rri subl.eq, r0, r0, 7, 0x100000000, F_Z, 0xfffffff9, F_Z
    testl_rri subl.eq, r0, r0, 7, 0x100000000, 0, 0x100000000, 0
    testl_rri subl.ne, r0, r0, 1, 0x100000000, 0, 0xffffffff, 0
    testl_rri subl.ne, r0, r0, 1, 0x100000000, F_Z, 0x100000000, F_Z
    testl_rrr subl.mi, r0, r0, r2, 0x100000000, 1, F_N, 0xffffffff, F_N
    testl_rrr subl.mi, r0, r0, r2, 0x100000000, 1, 0, 0x100000000, 0
    testl_rri subl.cs, r0, r0, 0xffffffff, 0x1ffffffff, F_C, 0x100000000, F_C
    testl_rri subl.cs, r0, r0, 0xffffffff, 0x1ffffffff, 0, 0x1ffffffff, 0
    testl_rri subl.cc, r0, r0, 5, 0x100000000, 0, 0xfffffffb, 0
    testl_rri subl.vs, r0, r0, 8, 0xffffffff00000007, F_V, \
             0xfffffffeffffffff, F_V
    testl_rrr subl.ge, r0, r0, r2, 0x100000000, 0x100000000, F_N | F_V, 0, \
             F_N | F_V
    testl_rrr subl.hi, r0, r0, r2, 0x100000000, 1, 0, 0xffffffff, 0

    /* subl.cc.f: the flags are not changed if the condition is false */
    testl_rri subl.eq.f, r0, r0, 1, 0, F_Z, 0xffffffffffffffff, F_N | F_C
    testl_rri subl.eq.f, r0, r0, 1, 0, F_N | F_C | F_V, 0, F_N | F_C | F_V
    testl_rri subl.ne.f, r0, r0, 1, 0x8000000000000000, 0, \
             0x7fffffffffffffff, F_V
    testl_rri subl.ne.f, r0, r0, 1, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV

    /* sbcl a, b, c: a = b - c - C */
    testl_rrr sbcl, r0, r1, r2, 12, 5, 0, 7, 0
    testl_rrr sbcl, r0, r1, r2, 12, 5, F_C, 6, F_C
    testl_rrr sbcl, r0, r1, r2, 5, 5, F_C, 0xffffffffffffffff, F_C
    testl_rrr sbcl, r0, r1, r2, 0x100000000, 0, F_C, 0xffffffff, F_C
    testl_rrr sbcl, r0, r1, r2, 0, 0xffffffffffffffff, F_C, 0, F_C
    testl_rrr sbcl, r1, r1, r2, 0x123456789abcdef0, 0x1111111122222222, F_C, \
             0x1234567789abccd, F_C
    testl_rri sbcl, r0, r1, 63, 0x100000000, F_C, 0xffffffc0, F_C
    testl_rri sbcl, r0, r1, 0x12345678, 0x1000000000, F_C, 0xfedcba987, F_C
    testl_rri sbcl, r0, r1, -1, 0xffffffff, F_C, 0xffffffff, F_C
    testl_rir sbcl, r0, 0xffffffff, r2, 0x100000000, F_C, 0xfffffffffffffffe, \
             F_C

    /* sbcl.f: the carry in changes the flags */
    testl_rrr sbcl.f, r0, r1, r2, 5, 5, F_Z | F_N | F_V, 0, F_Z
    testl_rrr sbcl.f, r0, r1, r2, 5, 5, F_ZNCV, 0xffffffffffffffff, F_N | F_C
    testl_rrr sbcl.f, r0, r1, r2, 1, 0, F_ZNCV, 0, F_Z
    testl_rrr sbcl.f, r0, r1, r2, 0, 0, F_ZNCV, 0xffffffffffffffff, F_N | F_C
    testl_rrr sbcl.f, r0, r1, r2, 0x100000000, 0, F_ZNCV, 0xffffffff, 0
    testl_rrr sbcl.f, r0, r1, r2, 0x8000000000000000, 0, F_ZNCV, \
             0x7fffffffffffffff, F_V
    testl_rrr sbcl.f, r0, r1, r2, 0x8000000000000000, 1, F_ZNCV, \
             0x7ffffffffffffffe, F_V
    testl_rrr sbcl.f, r0, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_ZNCV, 0x7fffffffffffffff, F_C
    testl_rrr sbcl.f, r0, r1, r2, 0xffffffffffffffff, 0xffffffffffffffff, \
             F_ZNCV, 0xffffffffffffffff, F_N | F_C
    testl_rrr sbcl.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_Z | F_V
    testl_rrr sbcl.f, r0, r1, r2, 0x80000000, 0, F_ZNCV, 0x7fffffff, 0
    testl_rri sbcl.f, r1, r1, -3, 5, F_ZNCV, 7, F_C
    testl_rri sbcl.f, r0, r1, 63, 63, F_C, 0xffffffffffffffff, F_N | F_C
    testl_rir sbcl.f, r0, 0xffffffff, r2, 0xffffffff, F_C, \
             0xffffffffffffffff, F_N | F_C

    /* sbcl.cc: the condition cs and the carry in are the same flag */
    testl_rri sbcl.cs, r0, r0, 5, 0x100000000, F_C, 0xfffffffa, F_C
    testl_rri sbcl.cs, r0, r0, 5, 0x100000000, 0, 0x100000000, 0
    testl_rri sbcl.cc, r0, r0, 5, 0x100000000, 0, 0xfffffffb, 0
    testl_rrr sbcl.eq, r0, r0, r2, 0x100000000, 1, F_Z | F_C, 0xfffffffe, \
             F_Z | F_C
    testl_rrr sbcl.eq, r0, r0, r2, 0x100000000, 1, F_C, 0x100000000, F_C
    testl_rrr sbcl.ne.f, r0, r0, r2, 0, 0, F_N | F_C | F_V, \
             0xffffffffffffffff, F_N | F_C
    testl_rrr sbcl.ne.f, r0, r0, r2, 0, 0, F_ZNCV, 0, F_ZNCV

    /* sub1l a, b, c: a = b - (c << 1) */
    testl_rrr sub1l, r0, r1, r2, 100, 3, F_ZNCV, 94, F_ZNCV
    testl_rrr sub1l, r0, r1, r2, 0x100000000, 0x80000000, F_ZNCV, 0, F_ZNCV
    testl_rrr sub1l, r0, r1, r2, 0x12345678, 0x7fffffffffffffff, F_ZNCV, \
             0x1234567a, F_ZNCV
    testl_rrr sub1l, r0, r1, r2, 5, 0x8000000000000000, F_ZNCV, 5, F_ZNCV
    testl_rrr sub1l, r0, r1, r2, 5, 0xffffffffffffffff, F_ZNCV, 7, F_ZNCV
    testl_rri sub1l, r0, r1, 5, 100, F_ZNCV, 90, F_ZNCV
    testl_rri sub1l, r1, r1, -100, 0x100000000, F_ZNCV, 0x1000000c8, F_ZNCV
    testl_rri sub1l, r0, r1, 0x80000000, 0x100000000, F_ZNCV, 0, F_ZNCV
    testl_rri sub1l, r0, r1, -1, 0, F_ZNCV, 2, F_ZNCV
    testl_rir sub1l, r0, 0x12345678, r2, 0x80000000, F_ZNCV, \
             0xffffffff12345678, F_ZNCV
    testl_rrr sub1l.f, r0, r1, r2, 8, 4, F_ZNCV, 0, F_Z
    testl_rrr sub1l.f, r0, r1, r2, 0, 0x8000000000000000, F_ZNCV, 0, F_Z
    testl_rrr sub1l.f, r0, r1, r2, 0x8000000000000000, 0x4000000000000000, \
             F_ZNCV, 0, F_Z
    testl_rrr sub1l.f, r0, r1, r2, 0x7fffffffffffffff, 0xffffffffffffffff, \
             F_ZNCV, 0x8000000000000001, F_N | F_C | F_V
    testl_rrr sub1l.f, r0, r1, r2, 0x100000000, 0x80000000, F_ZNCV, 0, F_Z
    testl_rrr sub1l.f, r0, r1, r2, 0xfffffffffffffffe, 0xffffffffffffffff, 0, \
             0, F_Z
    testl_rri sub1l.eq, r0, r0, 5, 100, F_Z, 90, F_Z
    testl_rri sub1l.eq, r0, r0, 5, 100, 0, 100, 0

    /* sub2l a, b, c: a = b - (c << 2) */
    testl_rrr sub2l, r0, r1, r2, 100, 3, F_ZNCV, 88, F_ZNCV
    testl_rrr sub2l, r0, r1, r2, 0x100000000, 0x40000000, F_ZNCV, 0, F_ZNCV
    testl_rrr sub2l, r0, r1, r2, 0x12345678, 0x3fffffffffffffff, F_ZNCV, \
             0x1234567c, F_ZNCV
    testl_rrr sub2l, r0, r1, r2, 5, 0x4000000000000000, F_ZNCV, 5, F_ZNCV
    testl_rri sub2l, r0, r1, 10, 200, F_ZNCV, 160, F_ZNCV
    testl_rri sub2l, r0, r1, 0x40000000, 0x100000000, F_ZNCV, 0, F_ZNCV
    testl_rri sub2l, r0, r1, -1, 0, F_ZNCV, 4, F_ZNCV
    testl_rir sub2l, r0, 0x12345678, r2, 0x40000000, F_ZNCV, \
             0xffffffff12345678, F_ZNCV
    testl_rrr sub2l.f, r0, r1, r2, 16, 4, F_ZNCV, 0, F_Z
    testl_rrr sub2l.f, r0, r1, r2, 0x8000000000000000, 0x1000000000000000, \
             F_ZNCV, 0x4000000000000000, F_V
    testl_rrr sub2l.f, r0, r1, r2, 0x7fffffffffffffff, 0xc000000000000000, \
             F_ZNCV, 0x7fffffffffffffff, 0
    testl_rrr sub2l.f, r0, r1, r2, 0xfffffffffffffffc, 0xffffffffffffffff, 0, \
             0, F_Z
    testl_rri sub2l.eq, r0, r0, 1, 50, F_Z, 46, F_Z
    testl_rri sub2l.eq, r0, r0, 1, 50, 0, 50, 0

    /* sub3l a, b, c: a = b - (c << 3) */
    testl_rrr sub3l, r0, r1, r2, 100, 3, F_ZNCV, 76, F_ZNCV
    testl_rrr sub3l, r0, r1, r2, 0x100000000, 0x20000000, F_ZNCV, 0, F_ZNCV
    testl_rrr sub3l, r0, r1, r2, 0x12345678, 0x1fffffffffffffff, F_ZNCV, \
             0x12345680, F_ZNCV
    testl_rrr sub3l, r0, r1, r2, 5, 0x2000000000000000, F_ZNCV, 5, F_ZNCV
    testl_rri sub3l, r0, r1, 10, 0x3e8, F_ZNCV, 920, F_ZNCV
    testl_rri sub3l, r0, r1, 0x10000000, 0x100000000, F_ZNCV, 0x80000000, \
             F_ZNCV
    testl_rir sub3l, r0, 0x12345678, r2, 0x10000000, F_ZNCV, \
             0xffffffff92345678, F_ZNCV
    testl_rrr sub3l.f, r0, r1, r2, 32, 4, F_ZNCV, 0, F_Z
    testl_rrr sub3l.f, r0, r1, r2, 0x8000000000000000, 0x1000000000000000, \
             F_ZNCV, 0, F_Z
    testl_rrr sub3l.f, r0, r1, r2, 0x7fffffffffffffff, 0xe000000000000000, \
             F_ZNCV, 0x7fffffffffffffff, 0
    testl_rrr sub3l.f, r0, r1, r2, 0xfffffffffffffff8, 0xffffffffffffffff, 0, \
             0, F_Z
    testl_rri sub3l.cs, r0, r0, 1, 0x100000000, F_C, 0xfffffff8, F_C
    testl_rri sub3l.cs, r0, r0, 1, 0x100000000, 0, 0x100000000, 0

    /* subl_s b, b, c */
    testl_rrr subl_s, r1, r1, r2, 12, 5, F_ZNCV, 7, F_ZNCV
    testl_rrr subl_s, r1, r1, r2, 0x100000000, 1, F_ZNCV, 0xffffffff, F_ZNCV
    testl_rrr subl_s, r12, r12, r13, 0x1000000000, 256, F_ZNCV, 0xfffffff00, \
             F_ZNCV
    testl_rrr subl_s, r14, r14, r15, 0x8000000000000000, 1, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV
    testl_rrr subl_s, r1, r1, r1, 0xdeadbeefcafef00d, 0xdeadbeefcafef00d, \
             F_ZNCV, 0, F_ZNCV

    /* subl_s sp, sp, u9 */
    testl_rri subl_s, sp, sp, 8, 0x10000, F_ZNCV, 0xfff8, F_ZNCV
    testl_rri subl_s, sp, sp, 508, 0x100000100, F_ZNCV, 0xffffff04, F_ZNCV
    testl_rri subl_s, sp, sp, 256, 0x80000000, F_ZNCV, 0x7fffff00, F_ZNCV

    test_end
