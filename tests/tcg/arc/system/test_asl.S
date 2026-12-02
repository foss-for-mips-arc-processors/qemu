/*
 * ASL and ASL_S: arithmetic shift left
 */

#include "macros.inc"

    test_begin

    /* asl b, c */
    test_rr asl, r0, r1, 1, F_ZNCV, 2, F_ZNCV
    test_rr asl, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr asl, r0, r1, 0x40000000, F_ZNCV, 0x80000000, F_ZNCV
    test_rr asl, r0, r1, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_rr asl, r0, r1, 0xffffffff, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rr asl, r1, r1, 0x12345678, F_ZNCV, 0x2468acf0, F_ZNCV

    /* asl b, u6 and asl b, limm */
    test_ri asl, r0, 5, F_ZNCV, 10, F_ZNCV
    test_ri asl, r0, 63, F_ZNCV, 126, F_ZNCV
    test_ri asl, r0, 0x12345678, F_ZNCV, 0x2468acf0, F_ZNCV
    test_ri asl, r0, 0x80000000, F_ZNCV, 0, F_ZNCV

    /* asl.f b, c */
    test_rr asl.f, r0, r1, 1, F_ZNCV, 2, 0
    test_rr asl.f, r0, r1, 0, F_ZNCV, 0, F_Z
    test_rr asl.f, r0, r1, 0x40000000, F_ZNCV, 0x80000000, F_N | F_V
    test_rr asl.f, r0, r1, 0x80000000, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr asl.f, r0, r1, 0xc0000000, F_ZNCV, 0x80000000, F_N | F_C
    test_rr asl.f, r0, r1, 0x7fffffff, F_ZNCV, 0xfffffffe, F_N | F_V
    test_rr asl.f, r0, r1, 0x40000000, 0, 0x80000000, F_N | F_V
    test_ri asl.f, r0, 0x80000000, F_ZNCV, 0, F_Z | F_C | F_V

    /* asl_s b, c */
    test_rr asl_s, r0, r1, 3, F_ZNCV, 6, F_ZNCV
    test_rr asl_s, r0, r1, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_rr asl_s, r13, r12, 0x40000001, F_ZNCV, 0x80000002, F_ZNCV

    /* asl a, b, c */
    test_rrr asl, r0, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr asl, r0, r1, r2, 0x12345678, 1, F_ZNCV, 0x2468acf0, F_ZNCV
    test_rrr asl, r0, r1, r2, 0x12345678, 4, F_ZNCV, 0x23456780, F_ZNCV
    test_rrr asl, r0, r1, r2, 0x0000ffff, 16, F_ZNCV, 0xffff0000, F_ZNCV
    test_rrr asl, r0, r1, r2, 3, 31, F_ZNCV, 0x80000000, F_ZNCV
    test_rrr asl, r0, r1, r2, 0xffffffff, 8, F_ZNCV, 0xffffff00, F_ZNCV
    /* Only c & 31 is used */
    test_rrr asl, r0, r1, r2, 0x12345678, 32, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr asl, r0, r1, r2, 0x12345678, 33, F_ZNCV, 0x2468acf0, F_ZNCV
    test_rrr asl, r0, r1, r2, 0x12345678, 0xffffffff, F_ZNCV, 0, F_ZNCV
    test_rrr asl, r0, r1, r2, 1, 0xffffffff, F_ZNCV, 0x80000000, F_ZNCV
    /* The destination is a source */
    test_rrr asl, r5, r5, r6, 0x12345678, 4, F_ZNCV, 0x23456780, F_ZNCV
    test_rrr asl, r6, r5, r6, 0x12345678, 4, F_ZNCV, 0x23456780, F_ZNCV
    test_rrr asl, r5, r5, r5, 4, 4, F_ZNCV, 64, F_ZNCV
    test_rrr asl, r5, r5, r5, 33, 33, F_ZNCV, 66, F_ZNCV

    /* asl a, b, u6 */
    test_rri asl, r0, r1, 0, 1, F_ZNCV, 1, F_ZNCV
    test_rri asl, r0, r1, 1, 1, F_ZNCV, 2, F_ZNCV
    test_rri asl, r0, r1, 31, 1, F_ZNCV, 0x80000000, F_ZNCV
    test_rri asl, r0, r1, 4, 0x12345678, F_ZNCV, 0x23456780, F_ZNCV
    test_rri asl, r0, r1, 63, 3, F_ZNCV, 0x80000000, F_ZNCV

    /* asl b, b, s12 */
    test_rri asl, r1, r1, 100, 0x10, F_ZNCV, 0x100, F_ZNCV
    test_rri asl, r1, r1, -24, 0x12345678, F_ZNCV, 0x34567800, F_ZNCV
    test_rri asl, r1, r1, 2047, 3, F_ZNCV, 0x80000000, F_ZNCV

    /* asl a, b, limm and asl a, limm, c */
    test_rri asl, r0, r1, 0xfffffffe, 0x12345678, F_ZNCV, 0, F_ZNCV
    test_rri asl, r0, r1, 0xfffffffe, 3, F_ZNCV, 0xc0000000, F_ZNCV
    test_rir asl, r0, 0x12345678, r2, 4, F_ZNCV, 0x23456780, F_ZNCV
    test_rir asl, r0, 0x80000000, r2, 1, F_ZNCV, 0, F_ZNCV

    /* asl.f a, b, c */
    test_rrr asl.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z | F_V
    test_rrr asl.f, r0, r1, r2, 0x80000000, 1, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr asl.f, r0, r1, r2, 0x40000000, 2, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr asl.f, r0, r1, r2, 2, 31, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr asl.f, r0, r1, r2, 0x40000000, 1, F_ZNCV, 0x80000000, F_N | F_V
    test_rrr asl.f, r0, r1, r2, 1, 31, F_ZNCV, 0x80000000, F_N | F_V
    test_rrr asl.f, r0, r1, r2, 0xc0000000, 1, F_ZNCV, \
             0x80000000, F_N | F_C | F_V
    test_rrr asl.f, r0, r1, r2, 0x40000001, 4, F_ZNCV, 0x10, F_V
    test_rrr asl.f, r0, r1, r2, 0xffffffff, 4, F_ZNCV, \
             0xfffffff0, F_N | F_C | F_V
    /* C is the last bit shifted out, not any of them */
    test_rrr asl.f, r0, r1, r2, 0xc0000000, 2, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr asl.f, r0, r1, r2, 0x80000000, 2, F_ZNCV, 0, F_Z | F_V
    test_rrr asl.f, r0, r1, r2, 0xff000001, 8, F_ZNCV, 0x100, F_C | F_V
    test_rrr asl.f, r0, r1, r2, 0x00ffffff, 8, F_ZNCV, 0xffffff00, F_N | F_V
    test_rrr asl.f, r0, r1, r2, 0xffffffff, 31, F_ZNCV, \
             0x80000000, F_N | F_C | F_V
    /* A shift of 0 clears C */
    test_rrr asl.f, r0, r1, r2, 0xffffffff, 0, F_ZNCV, 0xffffffff, F_N | F_V
    test_rrr asl.f, r0, r1, r2, 0xffffffff, 32, F_ZNCV, 0xffffffff, F_N | F_V
    test_rrr asl.f, r0, r1, r2, 0x12345678, 4, 0, 0x23456780, F_C
    test_rrr asl.f, r8, r8, r9, 0x80000000, 1, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri asl.f, r0, r1, 4, 0xffffffff, F_ZNCV, \
             0xfffffff0, F_N | F_C | F_V
    test_rri asl.f, r0, r1, 2, 0xc0000000, F_ZNCV, 0, F_Z | F_C | F_V

    /* asl.cc b, b, c and asl.cc b, b, u6 */
    test_rrr asl.eq, r1, r1, r2, 3, 4, F_Z, 0x30, F_Z
    test_rrr asl.eq, r1, r1, r2, 3, 4, 0, 3, 0
    test_rrr asl.ne, r1, r1, r2, 5, 8, 0, 0x500, 0
    test_rrr asl.ne, r1, r1, r2, 5, 8, F_Z, 5, F_Z
    test_rri asl.eq, r1, r1, 4, 0x12345678, F_Z, 0x23456780, F_Z
    test_rri asl.eq, r1, r1, 4, 0x12345678, 0, 0x12345678, 0
    test_rrr asl.eq.f, r1, r1, r2, 0xffffffff, 4, 0, 0xffffffff, 0
    test_rrr asl.eq.f, r1, r1, r2, 0xffffffff, 4, F_Z, 0xfffffff0, F_N | F_C

#ifndef __ARCV3__
    /* asl_s c, b, u3 */
    test_rri asl_s, r2, r1, 0, 0x12345678, F_ZNCV, 0x12345678, F_ZNCV
    test_rri asl_s, r2, r1, 4, 0x12345678, F_ZNCV, 0x23456780, F_ZNCV
    test_rri asl_s, r3, r1, 7, 1, F_ZNCV, 0x80, F_ZNCV
    test_rri asl_s, r13, r12, 1, 0xc0000000, F_ZNCV, 0x80000000, F_ZNCV
    test_rri asl_s, r14, r12, 4, 0xff, F_ZNCV, 0xff0, F_ZNCV
    test_rri asl_s, r15, r0, 4, 0x00100001, F_ZNCV, 0x01000010, F_ZNCV
#endif

    /* asl_s b, b, c */
    test_rrr asl_s, r1, r1, r2, 0x12345678, 4, F_ZNCV, 0x23456780, F_ZNCV
    test_rrr asl_s, r1, r1, r2, 1, 31, F_ZNCV, 0x80000000, F_ZNCV
    test_rrr asl_s, r1, r1, r2, 0xdeadbeef, 0, F_ZNCV, 0xdeadbeef, F_ZNCV
    test_rrr asl_s, r1, r1, r1, 2, 2, F_ZNCV, 8, F_ZNCV
    test_rrr asl_s, r12, r12, r13, 0x00ffffff, 8, F_ZNCV, \
             0xffffff00, F_ZNCV

    /* asl_s b, b, u5: values above 7 do not fit asl_s c, b, u3 */
    test_rri asl_s, r1, r1, 31, 1, F_ZNCV, 0x80000000, F_ZNCV
    test_rri asl_s, r1, r1, 16, 0xffffffff, F_ZNCV, 0xffff0000, F_ZNCV
    test_rri asl_s, r12, r12, 8, 0xff, F_ZNCV, 0xff00, F_ZNCV
    test_rri asl_s, r1, r1, 9, 1, 0, 0x200, 0

    test_end
