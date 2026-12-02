/*
 * ASLL: arithmetic shift left, 64-bit
 */

#include "macros64.inc"

    test_begin

    /* asll b, c */
    testl_rr asll, r0, r1, 1, F_ZNCV, 2, F_ZNCV
    testl_rr asll, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    testl_rr asll, r0, r1, 0x4000000000000000, F_ZNCV, 0x8000000000000000, \
             F_ZNCV
    testl_rr asll, r0, r1, 0x8000000000000000, F_ZNCV, 0, F_ZNCV
    testl_rr asll, r0, r1, 0xffffffff, F_ZNCV, 0x1fffffffe, F_ZNCV
    testl_rr asll, r0, r1, 0x123456789abcdef0, F_ZNCV, 0x2468acf13579bde0, \
             F_ZNCV
    testl_rr asll, r0, r1, 0x8000000080000000, F_ZNCV, 0x100000000, F_ZNCV
    testl_rr asll, r1, r1, 0x8000000080000000, F_ZNCV, 0x100000000, F_ZNCV

    /* asll b, u6 and asll b, limm */
    testl_ri asll, r0, 5, F_ZNCV, 10, F_ZNCV
    testl_ri asll, r0, 63, F_ZNCV, 126, F_ZNCV
    testl_ri asll, r0, 0x7fffffff, F_ZNCV, 0xfffffffe, F_ZNCV
    testl_ri asll, r0, 0x80000000, F_ZNCV, 0x100000000, F_ZNCV
    testl_ri asll, r0, 0xfffffffe, F_ZNCV, 0x1fffffffc, F_ZNCV
    testl_ri asll, r0, -2, F_ZNCV, 0xfffffffffffffffc, F_ZNCV

    /* asll.f b, c */
    testl_rr asll.f, r0, r1, 0, F_ZNCV, 0, F_Z
    testl_rr asll.f, r0, r1, 0x4000000000000000, F_ZNCV, 0x8000000000000000, \
             F_N | F_V
    testl_rr asll.f, r0, r1, 0x8000000000000000, F_ZNCV, 0, F_Z | F_C | F_V
    testl_rr asll.f, r0, r1, 0xc000000000000000, F_ZNCV, 0x8000000000000000, \
             F_N | F_C
    testl_rr asll.f, r0, r1, 0xffffffff, F_ZNCV, 0x1fffffffe, 0
    testl_rr asll.f, r0, r1, 0x123456789abcdef0, F_ZNCV, 0x2468acf13579bde0, 0
    testl_rr asll.f, r0, r1, 0x8000000000000001, F_ZNCV, 2, F_C | F_V
    testl_rr asll.f, r0, r1, 0x4000000000000000, 0, 0x8000000000000000, \
             F_N | F_V
    testl_rr asll.f, r0, r1, 0x8000000000000000, 0, 0, F_Z | F_C | F_V
    testl_rr asll.f, r1, r1, 0xc000000000000000, F_ZNCV, 0x8000000000000000, \
             F_N | F_C

    /* asll.f b, u6 and asll.f b, limm */
    testl_ri asll.f, r0, 5, F_ZNCV, 10, 0
    testl_ri asll.f, r0, 63, F_ZNCV, 126, 0
    testl_ri asll.f, r0, 0x80000000, F_ZNCV, 0x100000000, 0
    testl_ri asll.f, r0, -2, F_ZNCV, 0xfffffffffffffffc, F_N | F_C
    testl_ri asll.f, r0, 5, 0, 10, 0

    /* asll a, b, c */
    testl_rrr asll, r0, r1, r2, 0x123456789abcdef0, 0, F_ZNCV, \
              0x123456789abcdef0, F_ZNCV
    testl_rrr asll, r0, r1, r2, 0x123456789abcdef0, 1, F_ZNCV, \
              0x2468acf13579bde0, F_ZNCV
    testl_rrr asll, r0, r1, r2, 0x123456789abcdef0, 4, F_ZNCV, \
              0x23456789abcdef00, F_ZNCV
    testl_rrr asll, r0, r1, r2, 1, 31, F_ZNCV, 0x80000000, F_ZNCV
    testl_rrr asll, r0, r1, r2, 1, 32, F_ZNCV, 0x100000000, F_ZNCV
    testl_rrr asll, r0, r1, r2, 1, 33, F_ZNCV, 0x200000000, F_ZNCV
    testl_rrr asll, r0, r1, r2, 1, 62, F_ZNCV, 0x4000000000000000, F_ZNCV
    testl_rrr asll, r0, r1, r2, 3, 63, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rrr asll, r0, r1, r2, 0xffffffffffffffff, 32, F_ZNCV, \
              0xffffffff00000000, F_ZNCV
    testl_rrr asll, r0, r1, r2, 0xffffffff, 16, F_ZNCV, 0xffffffff0000, F_ZNCV
    testl_rrr asll, r0, r1, r2, 0xffffffff, 32, F_ZNCV, 0xffffffff00000000, \
              F_ZNCV
    testl_rrr asll, r0, r1, r2, 0x180000000, 31, F_ZNCV, 0xc000000000000000, \
              F_ZNCV
    testl_rrr asll, r0, r1, r2, 0x123456789abcdef0, 40, F_ZNCV, \
              0xbcdef00000000000, F_ZNCV
    /* Only c & 63 is used, c is a 64-bit register */
    testl_rrr asll, r0, r1, r2, 0x123456789abcdef0, 64, F_ZNCV, \
              0x123456789abcdef0, F_ZNCV
    testl_rrr asll, r0, r1, r2, 0x123456789abcdef0, 65, F_ZNCV, \
              0x2468acf13579bde0, F_ZNCV
    testl_rrr asll, r0, r1, r2, 0x123456789abcdef0, 127, F_ZNCV, 0, F_ZNCV
    testl_rrr asll, r0, r1, r2, 1, 0x100000003, F_ZNCV, 8, F_ZNCV
    testl_rrr asll, r0, r1, r2, 3, 0xffffffffffffffbf, F_ZNCV, \
              0x8000000000000000, F_ZNCV
    /* The destination is a source */
    testl_rrr asll, r5, r5, r6, 1, 31, F_ZNCV, 0x80000000, F_ZNCV
    testl_rrr asll, r6, r5, r6, 1, 31, F_ZNCV, 0x80000000, F_ZNCV
    testl_rrr asll, r5, r5, r5, 0x123456789abcdef, 0x123456789abcdef, F_ZNCV, \
              0xe6f7800000000000, F_ZNCV
    testl_rrr asll, r5, r5, r5, 0x8000000000000004, 0x8000000000000004, \
              F_ZNCV, 64, F_ZNCV

    /* asll a, b, u6 */
    testl_rri asll, r0, r1, 0, 1, F_ZNCV, 1, F_ZNCV
    testl_rri asll, r0, r1, 1, 1, F_ZNCV, 2, F_ZNCV
    testl_rri asll, r0, r1, 32, 1, F_ZNCV, 0x100000000, F_ZNCV
    testl_rri asll, r0, r1, 33, 1, F_ZNCV, 0x200000000, F_ZNCV
    testl_rri asll, r0, r1, 40, 1, F_ZNCV, 0x10000000000, F_ZNCV
    testl_rri asll, r0, r1, 63, 1, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rri asll, r0, r1, 4, 0x123456789abcdef0, F_ZNCV, \
              0x23456789abcdef00, F_ZNCV

    /* asll b, b, s12: values outside 0..63 */
    testl_rri asll, r1, r1, 64, 1, F_ZNCV, 1, F_ZNCV
    testl_rri asll, r1, r1, 100, 16, F_ZNCV, 0x10000000000, F_ZNCV
    testl_rri asll, r1, r1, -24, 0x123456789abcdef0, F_ZNCV, \
              0xbcdef00000000000, F_ZNCV
    testl_rri asll, r1, r1, 2047, 3, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rri asll, r1, r1, -2048, 0x123456789abcdef0, F_ZNCV, \
              0x123456789abcdef0, F_ZNCV

    /* asll a, b, limm and asll a, limm, c */
    /* limm 0x80000000 and above is zero-extended, negative is sign-extended */
    testl_rri asll, r0, r1, 2048, 1, F_ZNCV, 1, F_ZNCV
    testl_rri asll, r0, r1, 0x7fffffff, 0x123456789abcdef0, F_ZNCV, 0, F_ZNCV
    testl_rri asll, r0, r1, 0x80000000, 3, F_ZNCV, 3, F_ZNCV
    testl_rri asll, r0, r1, 0xfffffffe, 1, F_ZNCV, 0x4000000000000000, F_ZNCV
    testl_rri asll, r0, r1, -2, 1, F_ZNCV, 0x4000000000000000, F_ZNCV
    testl_rri asll, r0, r1, 0x12345678, 0x123456789abcdef0, F_ZNCV, \
              0xf000000000000000, F_ZNCV
    testl_rir asll, r0, 0x12345678, r2, 4, F_ZNCV, 0x123456780, F_ZNCV
    testl_rir asll, r0, 0x80000000, r2, 1, F_ZNCV, 0x100000000, F_ZNCV
    testl_rir asll, r0, 0x80000000, r2, 33, F_ZNCV, 0, F_ZNCV
    testl_rir asll, r0, 0xfffffffe, r2, 1, F_ZNCV, 0x1fffffffc, F_ZNCV
    testl_rir asll, r0, -2, r2, 62, F_ZNCV, 0x8000000000000000, F_ZNCV

    /* asll.f a, b, c */
    testl_rrr asll.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z | F_V
    testl_rrr asll.f, r0, r1, r2, 1, 63, F_ZNCV, 0x8000000000000000, F_N | F_V
    testl_rrr asll.f, r0, r1, r2, 0x8000000000000000, 1, F_ZNCV, 0, \
              F_Z | F_C | F_V
    testl_rrr asll.f, r0, r1, r2, 0x4000000000000000, 1, F_ZNCV, \
              0x8000000000000000, F_N | F_V
    testl_rrr asll.f, r0, r1, r2, 0xc000000000000000, 1, F_ZNCV, \
              0x8000000000000000, F_N | F_C | F_V
    testl_rrr asll.f, r0, r1, r2, 0x8000000000000000, 2, F_ZNCV, 0, F_Z | F_V
    testl_rrr asll.f, r0, r1, r2, 0xffffffff, 32, F_ZNCV, 0xffffffff00000000, \
              F_N | F_V
    testl_rrr asll.f, r0, r1, r2, 0x1ffffffff, 31, F_ZNCV, \
              0xffffffff80000000, F_N | F_V
    testl_rrr asll.f, r0, r1, r2, 0x1ffffffff, 33, F_ZNCV, \
              0xfffffffe00000000, F_N | F_C | F_V
    testl_rrr asll.f, r0, r1, r2, 0xffffffffffffffff, 63, F_ZNCV, \
              0x8000000000000000, F_N | F_C | F_V
    testl_rrr asll.f, r0, r1, r2, 0xff00000000000001, 8, F_ZNCV, 0x100, \
              F_C | F_V
    testl_rrr asll.f, r0, r1, r2, 0x123456789abcdef0, 12, F_ZNCV, \
              0x456789abcdef0000, F_C | F_V
    testl_rrr asll.f, r0, r1, r2, 0xffffffffffffff, 9, F_ZNCV, \
              0xfffffffffffffe00, F_N | F_C | F_V
    /* A shift of 0 clears C, and V is kept */
    testl_rrr asll.f, r0, r1, r2, 0xffffffffffffffff, 0, F_ZNCV, \
              0xffffffffffffffff, F_N | F_V
    testl_rrr asll.f, r0, r1, r2, 0x8000000000000000, 64, F_ZNCV, \
              0x8000000000000000, F_N | F_V
    testl_rrr asll.f, r0, r1, r2, 0x100000000, 0xffffffffffffffc0, F_ZNCV, \
              0x100000000, F_V
    /* Starting without flags */
    testl_rrr asll.f, r0, r1, r2, 0x123456789abcdef0, 4, 0, \
              0x23456789abcdef00, F_C
    testl_rrr asll.f, r0, r1, r2, 0xffffffffffffffff, 4, 0, \
              0xfffffffffffffff0, F_N | F_C
    testl_rrr asll.f, r8, r8, r9, 0, 0, F_ZNCV, 0, F_Z | F_V

    /* asll.f a, b, u6, asll.f b, b, s12 and limm */
    testl_rri asll.f, r0, r1, 4, 0xffffffffffffffff, F_ZNCV, \
              0xfffffffffffffff0, F_N | F_C | F_V
    testl_rri asll.f, r0, r1, 63, 0x8000000000000001, F_ZNCV, \
              0x8000000000000000, F_N | F_V
    testl_rri asll.f, r0, r1, 1, 0x8000000000000001, 0, 2, F_C
    testl_rri asll.f, r0, r1, 0, 0xffffffffffffffff, F_ZNCV, \
              0xffffffffffffffff, F_N | F_V
    testl_rri asll.f, r0, r1, 64, 0xff00000000000001, F_ZNCV, \
              0xff00000000000001, F_N | F_V
    testl_rri asll.f, r0, r1, 0x80000000, 0xffffffff00000000, F_ZNCV, \
              0xffffffff00000000, F_N | F_V
    testl_rri asll.f, r0, r1, -2, 0x123456789abcdef0, F_ZNCV, 0, F_Z | F_V
    testl_rri asll.f, r1, r1, -24, 0xffffffffffffffff, F_ZNCV, \
              0xffffff0000000000, F_N | F_C | F_V
    testl_rri asll.f, r1, r1, 100, 1, F_ZNCV, 0x1000000000, F_V
    testl_rri asll.f, r1, r1, 65, 0x8000000000000001, 0, 2, F_C
    testl_rir asll.f, r0, 0x80000000, r2, 33, F_ZNCV, 0, F_Z | F_C | F_V
    testl_rir asll.f, r0, -2, r2, 1, F_ZNCV, 0xfffffffffffffffc, \
              F_N | F_C | F_V
    testl_rir asll.f, r0, -2, r2, 63, 0, 0, F_Z | F_C

    /* asll.cc b, b, c and asll.cc b, b, u6 */
    testl_rrr asll.eq, r1, r1, r2, 0x123456789abcdef0, 4, F_Z, \
              0x23456789abcdef00, F_Z
    testl_rrr asll.eq, r1, r1, r2, 0x123456789abcdef0, 4, 0, \
              0x123456789abcdef0, 0
    testl_rri asll.eq, r1, r1, 8, 0x123456789abcdef0, F_Z, \
              0x3456789abcdef000, F_Z
    testl_rri asll.eq, r1, r1, 8, 0x123456789abcdef0, 0, 0x123456789abcdef0, 0
    testl_rrr asll.ne, r1, r1, r2, 0x123456789abcdef0, 4, 0, \
              0x23456789abcdef00, 0
    testl_rrr asll.ne, r1, r1, r2, 0x123456789abcdef0, 4, F_Z, \
              0x123456789abcdef0, F_Z
    testl_rri asll.ne, r1, r1, 8, 0x123456789abcdef0, 0, 0x3456789abcdef000, 0
    testl_rri asll.ne, r1, r1, 8, 0x123456789abcdef0, F_Z, \
              0x123456789abcdef0, F_Z
    testl_rrr asll.cs, r1, r1, r2, 0x123456789abcdef0, 4, F_C, \
              0x23456789abcdef00, F_C
    testl_rrr asll.cs, r1, r1, r2, 0x123456789abcdef0, 4, F_Z | F_N | F_V, \
              0x123456789abcdef0, F_Z | F_N | F_V
    testl_rrr asll.mi, r1, r1, r2, 0x123456789abcdef0, 4, F_N, \
              0x23456789abcdef00, F_N
    testl_rrr asll.mi, r1, r1, r2, 0x123456789abcdef0, 4, F_Z | F_C | F_V, \
              0x123456789abcdef0, F_Z | F_C | F_V
    testl_rrr asll.eq.f, r1, r1, r2, 0xffffffff, 3, 0, 0xffffffff, 0
    testl_rrr asll.eq.f, r1, r1, r2, 0xffffffff, 3, F_Z, 0x7fffffff8, 0
    testl_rrr asll.eq.f, r1, r1, r2, 0xffffffff, 3, F_Z | F_C | F_V, \
              0x7fffffff8, F_V
    testl_rri asll.eq.f, r1, r1, 63, 0xffffffff, F_Z | F_V, \
              0x8000000000000000, F_N | F_C | F_V
    testl_rri asll.ne.f, r1, r1, 63, 0xffffffff, F_N | F_C | F_V, \
              0x8000000000000000, F_N | F_C | F_V

    test_end
