/*
 * LSRL: logical shift right, 64-bit
 */

#include "macros64.inc"

    test_begin

    /* lstl b, c */
    testl_rr lstl, r0, r1, 4, F_ZNCV, 2, F_ZNCV
    testl_rr lstl, r0, r1, 1, F_ZNCV, 0, F_ZNCV
    testl_rr lstl, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    testl_rr lstl, r0, r1, 0x8000000000000000, F_ZNCV, 0x4000000000000000, \
             F_ZNCV
    testl_rr lstl, r0, r1, 0xffffffffffffffff, F_ZNCV, 0x7fffffffffffffff, \
             F_ZNCV
    testl_rr lstl, r0, r1, 0x100000000, F_ZNCV, 0x80000000, F_ZNCV
    testl_rr lstl, r0, r1, 0xfedcba9876543210, F_ZNCV, 0x7f6e5d4c3b2a1908, \
             F_ZNCV
    testl_rr lstl, r0, r1, 0x8000000000000001, F_ZNCV, 0x4000000000000000, \
             F_ZNCV
    testl_rr lstl, r1, r1, 0x8000000000000001, F_ZNCV, 0x4000000000000000, \
             F_ZNCV

    /* lstl b, u6 and lstl b, limm */
    testl_ri lstl, r0, 8, F_ZNCV, 4, F_ZNCV
    testl_ri lstl, r0, 63, F_ZNCV, 31, F_ZNCV
    testl_ri lstl, r0, 0x7fffffff, F_ZNCV, 0x3fffffff, F_ZNCV
    testl_ri lstl, r0, 0x80000000, F_ZNCV, 0x40000000, F_ZNCV
    testl_ri lstl, r0, 0xfffffffe, F_ZNCV, 0x7fffffff, F_ZNCV
    testl_ri lstl, r0, -2, F_ZNCV, 0x7fffffffffffffff, F_ZNCV

    /* lstl.f b, c */
    testl_rr lstl.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_V
    testl_rr lstl.f, r0, r1, 1, F_ZNCV, 0, F_Z | F_C | F_V
    testl_rr lstl.f, r0, r1, 2, F_ZNCV, 1, F_V
    testl_rr lstl.f, r0, r1, 0x8000000000000000, F_ZNCV, 0x4000000000000000, \
             F_V
    testl_rr lstl.f, r0, r1, 0x8000000000000001, F_ZNCV, 0x4000000000000000, \
             F_C | F_V
    testl_rr lstl.f, r0, r1, 0xffffffffffffffff, F_ZNCV, 0x7fffffffffffffff, \
             F_C | F_V
    testl_rr lstl.f, r0, r1, 0x7fffffffffffffff, F_ZNCV, 0x3fffffffffffffff, \
             F_C | F_V
    testl_rr lstl.f, r0, r1, 0x123456789abcdef0, F_ZNCV, 0x91a2b3c4d5e6f78, F_V
    testl_rr lstl.f, r0, r1, 0xfedcba9876543210, F_ZNCV, 0x7f6e5d4c3b2a1908, \
             F_V
    testl_rr lstl.f, r0, r1, 1, 0, 0, F_Z | F_C
    testl_rr lstl.f, r0, r1, 2, 0, 1, 0
    testl_rr lstl.f, r1, r1, 0x8000000000000000, F_ZNCV, 0x4000000000000000, \
             F_V

    /* lstl.f b, u6 and lstl.f b, limm */
    testl_ri lstl.f, r0, 5, F_ZNCV, 2, F_C | F_V
    testl_ri lstl.f, r0, 63, F_ZNCV, 31, F_C | F_V
    testl_ri lstl.f, r0, 0x80000000, F_ZNCV, 0x40000000, F_V
    testl_ri lstl.f, r0, -2, F_ZNCV, 0x7fffffffffffffff, F_V
    testl_ri lstl.f, r0, 5, 0, 2, F_C

    /* lsrl a, b, c */
    testl_rrr lsrl, r0, r1, r2, 0x123456789abcdef0, 0, F_ZNCV, \
              0x123456789abcdef0, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0x123456789abcdef0, 1, F_ZNCV, \
              0x91a2b3c4d5e6f78, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0x123456789abcdef0, 4, F_ZNCV, \
              0x123456789abcdef, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0x123456789abcdef0, 32, F_ZNCV, 0x12345678, \
              F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0xfedcba9876543210, 4, F_ZNCV, \
              0xfedcba987654321, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0xfedcba9876543210, 32, F_ZNCV, 0xfedcba98, \
              F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0x8000000000000000, 63, F_ZNCV, 1, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0xffffffffffffffff, 62, F_ZNCV, 3, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0xffffffffffffffff, 63, F_ZNCV, 1, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0x100000000, 32, F_ZNCV, 1, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0x100000000, 33, F_ZNCV, 0, F_ZNCV
    /* Only c & 63 is used, c is a 64-bit register */
    testl_rrr lsrl, r0, r1, r2, 0x123456789abcdef0, 64, F_ZNCV, \
              0x123456789abcdef0, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0x123456789abcdef0, 65, F_ZNCV, \
              0x91a2b3c4d5e6f78, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0xfedcba9876543210, 127, F_ZNCV, 1, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0xfedcba9876543210, 0xffffffffffffffff, \
              F_ZNCV, 1, F_ZNCV
    testl_rrr lsrl, r0, r1, r2, 0x8000000000000000, 0x100000003, F_ZNCV, \
              0x1000000000000000, F_ZNCV
    /* The destination is a source */
    testl_rrr lsrl, r5, r5, r6, 0x123456789abcdef0, 32, F_ZNCV, 0x12345678, \
              F_ZNCV
    testl_rrr lsrl, r6, r5, r6, 0x123456789abcdef0, 32, F_ZNCV, 0x12345678, \
              F_ZNCV
    testl_rrr lsrl, r5, r5, r5, 0x123456789abcdef, 0x123456789abcdef, F_ZNCV, \
              0x246, F_ZNCV
    testl_rrr lsrl, r5, r5, r5, 0x8000000000000004, 0x8000000000000004, \
              F_ZNCV, 0x800000000000000, F_ZNCV

    /* lsrl a, b, u6 */
    testl_rri lsrl, r0, r1, 0, 1, F_ZNCV, 1, F_ZNCV
    testl_rri lsrl, r0, r1, 1, 0x8000000000000000, F_ZNCV, \
              0x4000000000000000, F_ZNCV
    testl_rri lsrl, r0, r1, 32, 0x8000000000000000, F_ZNCV, 0x80000000, F_ZNCV
    testl_rri lsrl, r0, r1, 63, 0x8000000000000000, F_ZNCV, 1, F_ZNCV
    testl_rri lsrl, r0, r1, 4, 0x100, F_ZNCV, 16, F_ZNCV
    testl_rri lsrl, r0, r1, 40, 0x123456789abcdef0, F_ZNCV, 0x123456, F_ZNCV
    testl_rri lsrl, r0, r1, 40, 0xfedcba9876543210, F_ZNCV, 0xfedcba, F_ZNCV

    /* lsrl b, b, s12: values outside 0..63 */
    testl_rri lsrl, r1, r1, 64, 0x8000000000000000, F_ZNCV, \
              0x8000000000000000, F_ZNCV
    testl_rri lsrl, r1, r1, 100, 0x100, F_ZNCV, 0, F_ZNCV
    testl_rri lsrl, r1, r1, -24, 0xfedcba9876543210, F_ZNCV, 0xfedcba, F_ZNCV
    testl_rri lsrl, r1, r1, 2047, 0x8000000000000000, F_ZNCV, 1, F_ZNCV
    testl_rri lsrl, r1, r1, -2048, 0x123456789abcdef0, F_ZNCV, \
              0x123456789abcdef0, F_ZNCV

    /* lsrl a, b, limm and lsrl a, limm, c */
    /* limm 0x80000000 and above is zero-extended, negative is sign-extended */
    testl_rri lsrl, r0, r1, 2048, 0x8000000000000000, F_ZNCV, \
              0x8000000000000000, F_ZNCV
    testl_rri lsrl, r0, r1, 0x7fffffff, 0xfedcba9876543210, F_ZNCV, 1, F_ZNCV
    testl_rri lsrl, r0, r1, 0x80000000, 0xfedcba9876543210, F_ZNCV, \
              0xfedcba9876543210, F_ZNCV
    testl_rri lsrl, r0, r1, 0xfffffffe, 0x8000000000000000, F_ZNCV, 2, F_ZNCV
    testl_rri lsrl, r0, r1, -2, 0x8000000000000000, F_ZNCV, 2, F_ZNCV
    testl_rri lsrl, r0, r1, 0x12345678, 0x123456789abcdef0, F_ZNCV, 18, F_ZNCV
    testl_rir lsrl, r0, 0x12345678, r2, 4, F_ZNCV, 0x1234567, F_ZNCV
    testl_rir lsrl, r0, 0x80000000, r2, 1, F_ZNCV, 0x40000000, F_ZNCV
    testl_rir lsrl, r0, 0x80000000, r2, 33, F_ZNCV, 0, F_ZNCV
    testl_rir lsrl, r0, 0xfffffffe, r2, 1, F_ZNCV, 0x7fffffff, F_ZNCV
    testl_rir lsrl, r0, -2, r2, 1, F_ZNCV, 0x7fffffffffffffff, F_ZNCV
    testl_rir lsrl, r0, -2, r2, 63, F_ZNCV, 1, F_ZNCV

    /* lsrl.f a, b, c */
    testl_rrr lsrl.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z | F_V
    testl_rrr lsrl.f, r0, r1, r2, 1, 1, F_ZNCV, 0, F_Z | F_C | F_V
    testl_rrr lsrl.f, r0, r1, r2, 128, 8, F_ZNCV, 0, F_Z | F_C | F_V
    testl_rrr lsrl.f, r0, r1, r2, 0x8000000000000000, 1, F_ZNCV, \
              0x4000000000000000, F_V
    testl_rrr lsrl.f, r0, r1, r2, 0x8000000000000001, 1, F_ZNCV, \
              0x4000000000000000, F_C | F_V
    testl_rrr lsrl.f, r0, r1, r2, 0x8000000000000000, 63, F_ZNCV, 1, F_V
    testl_rrr lsrl.f, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, \
              0x7fffffffffffffff, F_C | F_V
    testl_rrr lsrl.f, r0, r1, r2, 0xfedcba9876543210, 4, F_ZNCV, \
              0xfedcba987654321, F_V
    testl_rrr lsrl.f, r0, r1, r2, 0xfedcba9876543210, 33, F_ZNCV, 0x7f6e5d4c, \
              F_V
    testl_rrr lsrl.f, r0, r1, r2, 0xffffffffffffffff, 63, F_ZNCV, 1, F_C | F_V
    testl_rrr lsrl.f, r0, r1, r2, 0xffffffffffffffff, 62, F_ZNCV, 3, F_C | F_V
    testl_rrr lsrl.f, r0, r1, r2, 0x180000000, 32, F_ZNCV, 1, F_C | F_V
    /* A shift of 0 clears C, and V is kept */
    testl_rrr lsrl.f, r0, r1, r2, 0xffffffffffffffff, 0, F_ZNCV, \
              0xffffffffffffffff, F_N | F_V
    testl_rrr lsrl.f, r0, r1, r2, 0xffffffffffffffff, 64, F_ZNCV, \
              0xffffffffffffffff, F_N | F_V
    testl_rrr lsrl.f, r0, r1, r2, 0x8000000000000000, 0xffffffffffffffc0, \
              F_ZNCV, 0x8000000000000000, F_N | F_V
    /* Starting without flags */
    testl_rrr lsrl.f, r0, r1, r2, 0x123456789abcdef0, 4, 0, \
              0x123456789abcdef, 0
    testl_rrr lsrl.f, r0, r1, r2, 0xfedcba9876543210, 4, 0, \
              0xfedcba987654321, 0
    testl_rrr lsrl.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, \
              0x7fffffffffffffff, F_C
    testl_rrr lsrl.f, r8, r8, r9, 0, 0, F_ZNCV, 0, F_Z | F_V

    /* lsrl.f a, b, u6, lsrl.f b, b, s12 and limm */
    testl_rri lsrl.f, r0, r1, 4, 0xffffffffffffffff, F_ZNCV, \
              0xfffffffffffffff, F_C | F_V
    testl_rri lsrl.f, r0, r1, 63, 0x8000000000000000, F_ZNCV, 1, F_V
    testl_rri lsrl.f, r0, r1, 63, 0x8000000000000001, 0, 1, 0
    testl_rri lsrl.f, r0, r1, 0, 0xfedcba9876543210, F_ZNCV, \
              0xfedcba9876543210, F_N | F_V
    testl_rri lsrl.f, r0, r1, 64, 0xfedcba9876543210, F_ZNCV, \
              0xfedcba9876543210, F_N | F_V
    testl_rri lsrl.f, r0, r1, 0x80000000, 0xffffffff00000000, F_ZNCV, \
              0xffffffff00000000, F_N | F_V
    testl_rri lsrl.f, r0, r1, 65, 0xfedcba9876543210, 0, 0x7f6e5d4c3b2a1908, 0
    testl_rri lsrl.f, r0, r1, -2, 0x123456789abcdef0, F_ZNCV, 0, F_Z | F_V
    testl_rri lsrl.f, r1, r1, -24, 0xffffffffffffffff, F_ZNCV, 0xffffff, \
              F_C | F_V
    testl_rri lsrl.f, r1, r1, 100, 0x100, F_ZNCV, 0, F_Z | F_V
    testl_rri lsrl.f, r1, r1, 2047, 0x8000000000000000, 0, 1, 0
    testl_rir lsrl.f, r0, 0x80000000, r2, 33, F_ZNCV, 0, F_Z | F_V
    testl_rir lsrl.f, r0, -2, r2, 1, F_ZNCV, 0x7fffffffffffffff, F_V
    testl_rir lsrl.f, r0, -2, r2, 63, 0, 1, F_C
    testl_rir lsrl.f, r0, 0x7fffffff, r2, 1, F_ZNCV, 0x3fffffff, F_C | F_V

    /* lsrl.cc b, b, c and lsrl.cc b, b, u6 */
    testl_rrr lsrl.eq, r1, r1, r2, 0xfedcba9876543210, 4, F_Z, \
              0xfedcba987654321, F_Z
    testl_rrr lsrl.eq, r1, r1, r2, 0xfedcba9876543210, 4, 0, \
              0xfedcba9876543210, 0
    testl_rri lsrl.eq, r1, r1, 8, 0xfedcba9876543210, F_Z, 0xfedcba98765432, \
              F_Z
    testl_rri lsrl.eq, r1, r1, 8, 0xfedcba9876543210, 0, 0xfedcba9876543210, 0
    testl_rrr lsrl.ne, r1, r1, r2, 0xfedcba9876543210, 4, 0, \
              0xfedcba987654321, 0
    testl_rrr lsrl.ne, r1, r1, r2, 0xfedcba9876543210, 4, F_Z, \
              0xfedcba9876543210, F_Z
    testl_rri lsrl.ne, r1, r1, 8, 0xfedcba9876543210, 0, 0xfedcba98765432, 0
    testl_rri lsrl.ne, r1, r1, 8, 0xfedcba9876543210, F_Z, \
              0xfedcba9876543210, F_Z
    testl_rrr lsrl.cs, r1, r1, r2, 0xfedcba9876543210, 4, F_C, \
              0xfedcba987654321, F_C
    testl_rrr lsrl.cs, r1, r1, r2, 0xfedcba9876543210, 4, F_Z | F_N | F_V, \
              0xfedcba9876543210, F_Z | F_N | F_V
    testl_rrr lsrl.mi, r1, r1, r2, 0xfedcba9876543210, 4, F_N, \
              0xfedcba987654321, F_N
    testl_rrr lsrl.mi, r1, r1, r2, 0xfedcba9876543210, 4, F_Z | F_C | F_V, \
              0xfedcba9876543210, F_Z | F_C | F_V
    testl_rrr lsrl.eq.f, r1, r1, r2, 0xffffffff00000000, 3, 0, \
              0xffffffff00000000, 0
    testl_rrr lsrl.eq.f, r1, r1, r2, 0xffffffff00000000, 3, F_Z, \
              0x1fffffffe0000000, 0
    testl_rrr lsrl.eq.f, r1, r1, r2, 0xffffffff00000000, 3, F_Z | F_C | F_V, \
              0x1fffffffe0000000, F_V
    testl_rri lsrl.eq.f, r1, r1, 63, 0xffffffff00000000, F_Z | F_V, 1, \
              F_C | F_V
    testl_rri lsrl.ne.f, r1, r1, 63, 0xffffffff00000000, F_N | F_C | F_V, 1, \
              F_C | F_V

    test_end
