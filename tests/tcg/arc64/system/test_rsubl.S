/*
 * RSUBL: 64-bit reverse subtraction, a = c - b
 */

#include "macros64.inc"

    test_begin

    /* rsubl a, b, c */
    testl_rrr rsubl, r0, r1, r2, 5, 12, F_ZNCV, 7, F_ZNCV
    testl_rrr rsubl, r0, r1, r2, 12, 5, F_ZNCV, 0xfffffffffffffff9, F_ZNCV
    testl_rrr rsubl, r0, r1, r2, 1, 0x100000000, F_ZNCV, 0xffffffff, F_ZNCV
    testl_rrr rsubl, r0, r1, r2, 0xffffffff, 0x100000000, F_ZNCV, 1, F_ZNCV
    testl_rrr rsubl, r0, r1, r2, 0x100000000, 0xffffffff, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rrr rsubl, r0, r1, r2, 0x1111111122222222, 0x123456789abcdef0, \
             F_ZNCV, 0x1234567789abcce, F_ZNCV
    testl_rrr rsubl, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 2, F_ZNCV
    testl_rrr rsubl, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffffffe, F_ZNCV
    testl_rrr rsubl, r0, r1, r2, 0x8000000000000000, 0, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rrr rsubl, r1, r1, r2, 7, 0x100000000, F_ZNCV, 0xfffffff9, F_ZNCV
    testl_rrr rsubl, r1, r1, r1, 0xcafebabe12345678, 0xcafebabe12345678, \
             F_ZNCV, 0, F_ZNCV

    /* rsubl a, b, u6: u6 is zero-extended */
    testl_rri rsubl, r0, r1, 5, 2, F_ZNCV, 3, F_ZNCV
    testl_rri rsubl, r0, r1, 2, 5, F_ZNCV, 0xfffffffffffffffd, F_ZNCV
    testl_rri rsubl, r0, r1, 63, 0, F_ZNCV, 63, F_ZNCV
    testl_rri rsubl, r0, r1, 63, 0x100000000, F_ZNCV, 0xffffffff0000003f, \
             F_ZNCV
    testl_rri rsubl, r0, r1, 1, 0xffffffffffffffff, F_ZNCV, 2, F_ZNCV
    testl_rri rsubl, r0, r1, 0, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rri rsubl, r1, r1, 50, 0x100000000, F_ZNCV, 0xffffffff00000032, \
             F_ZNCV

    /* rsubl b, b, s12: s12 is sign-extended */
    testl_rri rsubl, r1, r1, 1000, 0x100000000, F_ZNCV, 0xffffffff000003e8, \
             F_ZNCV
    testl_rri rsubl, r1, r1, 2047, 0, F_ZNCV, 0x7ff, F_ZNCV
    testl_rri rsubl, r1, r1, -1, 0x100000000, F_ZNCV, 0xfffffffeffffffff, \
             F_ZNCV
    testl_rri rsubl, r1, r1, -100, 5, F_ZNCV, 0xffffffffffffff97, F_ZNCV
    testl_rri rsubl, r1, r1, -2048, 0, F_ZNCV, 0xfffffffffffff800, F_ZNCV
    testl_rri rsubl, r1, r1, -2048, 0x7fffffffffffffff, F_ZNCV, \
             0x7ffffffffffff801, F_ZNCV

    /* rsubl a, b, limm: limm is zero-extended for 0x80000000..0xffffffff */
    testl_rri rsubl, r0, r1, 0x12345678, 0x1000000000, F_ZNCV, \
             0xfffffff012345678, F_ZNCV
    testl_rri rsubl, r0, r1, 0x80000000, 0x100000000, F_ZNCV, \
             0xffffffff80000000, F_ZNCV
    testl_rri rsubl, r0, r1, 0xffffffff, 0xffffffff, F_ZNCV, 0, F_ZNCV
    testl_rri rsubl, r0, r1, 0xffffffff, 0x100000000, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV

    /* rsubl a, b, limm: limm is sign-extended for -0x80000000..0x7fffffff */
    testl_rri rsubl, r0, r1, 0x7fffffff, 0x100000000, F_ZNCV, \
             0xffffffff7fffffff, F_ZNCV
    testl_rri rsubl, r0, r1, -1, 0xffffffff, F_ZNCV, 0xffffffff00000000, \
             F_ZNCV
    testl_rri rsubl, r0, r1, -0x80000000, 0, F_ZNCV, 0xffffffff80000000, \
             F_ZNCV

    /* rsubl a, limm, c */
    testl_rir rsubl, r0, 0x12345678, r2, 256, F_ZNCV, 0xffffffffedcbaa88, \
             F_ZNCV
    testl_rir rsubl, r0, 0, r2, 0x1cafebabe, F_ZNCV, 0x1cafebabe, F_ZNCV
    testl_rir rsubl, r0, 0xffffffff, r2, 0x100000000, F_ZNCV, 1, F_ZNCV
    testl_rir rsubl, r0, 0x80000000, r2, 0, F_ZNCV, 0xffffffff80000000, \
             F_ZNCV
    testl_rir rsubl, r0, -1, r2, 0, F_ZNCV, 1, F_ZNCV
    testl_rir rsubl, r0, -0x80000000, r2, 0x80000000, F_ZNCV, 0x100000000, \
             F_ZNCV

    /* rsubl.f: C is the borrow of c - b */
    testl_rrr rsubl.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    testl_rrr rsubl.f, r0, r1, r2, 2, 1, F_ZNCV, 0xffffffffffffffff, \
             F_N | F_C
    testl_rrr rsubl.f, r0, r1, r2, 1, 2, F_ZNCV, 1, 0
    testl_rrr rsubl.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z
    testl_rrr rsubl.f, r0, r1, r2, 1, 0x8000000000000000, F_ZNCV, \
             0x7fffffffffffffff, F_V
    testl_rrr rsubl.f, r0, r1, r2, 0xffffffffffffffff, 0x7fffffffffffffff, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr rsubl.f, r0, r1, r2, 0xffffffffffffffff, 0xfffffffffffffffe, \
             F_ZNCV, 0xffffffffffffffff, F_N | F_C
    testl_rrr rsubl.f, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 1, F_V
    testl_rrr rsubl.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0xffffffffffffffff, F_N | F_C | F_V
    testl_rrr rsubl.f, r0, r1, r2, 0x8000000000000000, 0, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V
    testl_rrr rsubl.f, r1, r1, r2, 7, 10, F_ZNCV, 3, 0

    /* rsubl.f: borrows and signs at bit 31 are not C, N or V */
    testl_rrr rsubl.f, r0, r1, r2, 1, 0x100000000, F_ZNCV, 0xffffffff, 0
    testl_rrr rsubl.f, r0, r1, r2, 1, 0x80000000, F_ZNCV, 0x7fffffff, 0
    testl_rrr rsubl.f, r0, r1, r2, 0x80000000, 0, F_ZNCV, 0xffffffff80000000, \
             F_N | F_C
    testl_rrr rsubl.f, r0, r1, r2, 0xffffffff, 0x7fffffff, F_ZNCV, \
             0xffffffff80000000, F_N | F_C
    testl_rrr rsubl.f, r0, r1, r2, 0x100000000, 0xffffffff, F_ZNCV, \
             0xffffffffffffffff, F_N | F_C
    testl_rri rsubl.f, r0, r1, 63, 63, F_ZNCV, 0, F_Z
    testl_rri rsubl.f, r0, r1, 63, 0x8000000000000000, F_ZNCV, \
             0x800000000000003f, F_N | F_C | F_V
    testl_rri rsubl.f, r1, r1, -5, 5, F_ZNCV, 0xfffffffffffffff6, F_N
    testl_rri rsubl.f, r0, r1, 0xffffffff, 0x100000000, F_ZNCV, \
             0xffffffffffffffff, F_N | F_C
    testl_rri rsubl.f, r0, r1, -1, 0x7fffffffffffffff, F_ZNCV, \
             0x8000000000000000, F_N
    testl_rir rsubl.f, r0, 0xffffffff, r2, 0xffffffff00000001, F_ZNCV, \
             0xfffffffe00000002, F_N
    testl_rir rsubl.f, r0, 0x7fffffff, r2, 0x7fffffff, F_ZNCV, 0, F_Z

    /* rsubl.f with all flags clear */
    testl_rrr rsubl.f, r0, r1, r2, 5, 5, 0, 0, F_Z
    testl_rrr rsubl.f, r0, r1, r2, 1, 0, 0, 0xffffffffffffffff, F_N | F_C
    testl_rrr rsubl.f, r0, r1, r2, 1, 0x8000000000000000, 0, \
             0x7fffffffffffffff, F_V
    testl_rrr rsubl.f, r0, r1, r2, 0xffffffffffffffff, 0x7fffffffffffffff, 0, \
             0x8000000000000000, F_N | F_C | F_V

    /* rsubl.cc: the destination is not changed if the condition is false */
    testl_rrr rsubl.eq, r0, r0, r2, 0x100000000, 0x300000000, F_Z, \
             0x200000000, F_Z
    testl_rrr rsubl.eq, r0, r0, r2, 0x100000000, 0x300000000, 0, 0x100000000, \
             0
    testl_rrr rsubl.ne, r0, r0, r2, 0x100000000, 0x300000000, 0, 0x200000000, \
             0
    testl_rrr rsubl.ne, r0, r0, r2, 0x100000000, 0x300000000, F_Z, \
             0x100000000, F_Z
    testl_rri rsubl.mi, r0, r0, 50, 0x100000000, F_N, 0xffffffff00000032, F_N
    testl_rri rsubl.mi, r0, r0, 50, 0x100000000, 0, 0x100000000, 0
    testl_rri rsubl.cs, r0, r0, 0xffffffff, 0x1ffffffff, F_C, \
             0xffffffff00000000, F_C
    testl_rri rsubl.cs, r0, r0, 0xffffffff, 0x1ffffffff, 0, 0x1ffffffff, 0
    testl_rri rsubl.cc, r0, r0, 5, 0x100000000, 0, 0xffffffff00000005, 0
    testl_rri rsubl.cc, r0, r0, 5, 0x100000000, F_C, 0x100000000, F_C
    testl_rri rsubl.vs, r0, r0, 1, 0x100000000, F_V, 0xffffffff00000001, F_V
    testl_rri rsubl.vs, r0, r0, 1, 0x100000000, F_N | F_C, 0x100000000, \
             F_N | F_C
    testl_rri rsubl.lt, r0, r0, 1, 0x100000000, F_N | F_V, 0x100000000, \
             F_N | F_V
    testl_rri rsubl.lt, r0, r0, 1, 0x100000000, F_N, 0xffffffff00000001, F_N

    /* rsubl.cc.f: the flags are not changed if the condition is false */
    testl_rri rsubl.eq.f, r0, r0, 1, 0, F_Z, 1, 0
    testl_rri rsubl.eq.f, r0, r0, 1, 0, F_N | F_C | F_V, 0, F_N | F_C | F_V
    testl_rri rsubl.ne.f, r0, r0, 1, 0x8000000000000000, 0, \
             0x8000000000000001, F_N | F_C | F_V
    testl_rri rsubl.ne.f, r0, r0, 1, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV

    test_end
