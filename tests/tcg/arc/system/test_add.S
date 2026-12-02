/*
 * ADD, ADC, ADD1, ADD2, ADD3 and their 16-bit forms
 */

#include "macros.inc"

    test_begin

    /* add a, b, c */
    test_rrr add, r0, r1, r2, 5, 7, F_ZNCV, 12, F_ZNCV

    /* add a, b, u6 */
    test_rri add, r0, r1, 3, 10, F_ZNCV, 13, F_ZNCV
    test_rri add, r0, r1, 63, 100, F_ZNCV, 163, F_ZNCV

    /* add b, b, s12 */
    test_rri add, r1, r1, 1000, 1000, F_ZNCV, 2000, F_ZNCV
    test_rri add, r1, r1, 2047, 1, F_ZNCV, 2048, F_ZNCV
    test_rri add, r1, r1, -100, 500, F_ZNCV, 400, F_ZNCV
    test_rri add, r1, r1, -2048, 3000, F_ZNCV, 952, F_ZNCV

    /* add a, b, limm */
    test_rri add, r0, r1, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV
    test_rri add, r0, r1, 0x12345678, 0x1000, F_ZNCV, 0x12346678, F_ZNCV
    test_rri add, r0, r1, 0xffffffff, 0, F_ZNCV, 0xffffffff, F_ZNCV

    /* add a, limm, c */
    test_rir add, r0, 0x12345600, r2, 0x100, F_ZNCV, 0x12345700, F_ZNCV

    /* add.f */
    test_rrr add.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z
    test_rrr add.f, r0, r1, r2, 1, 2, F_ZNCV, 3, 0
    test_rrr add.f, r0, r1, r2, 0x7fffffff, 1, F_ZNCV, \
             0x80000000, F_N | F_V
    test_rrr add.f, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 0, F_Z | F_C
    test_rrr add.f, r0, r1, r2, 0x80000000, 0x80000000, F_ZNCV, \
             0, F_Z | F_C | F_V
    test_rrr add.f, r0, r1, r2, 0xfffffffe, 0xffffffff, F_ZNCV, \
             0xfffffffd, F_N | F_C
    test_rrr add.f, r0, r1, r2, 0x80000000, 0xffffffff, F_ZNCV, \
             0x7fffffff, F_C | F_V
    test_rri add.f, r1, r1, -5, 5, F_ZNCV, 0, F_Z | F_C
    test_rri add.f, r0, r1, 0x40000000, 0x40000000, F_ZNCV, \
             0x80000000, F_N | F_V

    /* add.cc b, b, u6: the result is b when the condition is false */
    test_rri add.eq, r0, r0, 7, 5, F_Z, 12, F_Z
    test_rri add.eq, r0, r0, 7, 5, 0, 5, 0
    test_rri add.ne, r0, r0, 1, 100, 0, 101, 0
    test_rri add.ne, r0, r0, 1, 100, F_Z, 100, F_Z
    test_rri add.mi, r0, r0, 41, 1, F_N, 42, F_N
    test_rri add.mi, r0, r0, 41, 1, 0, 1, 0
    test_rri add.cs, r0, r0, 0x12345678, 0, F_C, 0x12345678, F_C
    test_rri add.cs, r0, r0, 0x12345678, 0, 0, 0, 0
    test_rri add.vs, r0, r0, 8, 7, F_V, 15, F_V
    test_rri add.vs, r0, r0, 8, 7, F_N | F_C, 7, F_N | F_C
    test_rri add.cc, r0, r0, 5, 10, 0, 15, 0
    test_rri add.cc, r0, r0, 5, 10, F_C, 10, F_C

    /* adc a, b, c: a = b + c + C */
    test_rrr adc, r0, r1, r2, 5, 7, 0, 12, 0
    test_rrr adc, r0, r1, r2, 5, 7, F_C, 13, F_C
    test_rri adc, r0, r1, 0x12345678, 0x10000000, F_C, 0x22345679, F_C

    test_rrr adc.f, r0, r1, r2, 0xfffffffe, 0, F_C, 0xffffffff, F_N
    test_rrr adc.f, r0, r1, r2, 0xffffffff, 0, F_C, 0, F_Z | F_C
    /* Only the carry in makes it overflow */
    test_rrr adc.f, r0, r1, r2, 0x7fffffff, 0, F_C, 0x80000000, F_N | F_V
    test_rrr adc.f, r0, r1, r2, 1, 0xffffffff, F_C, 1, F_C

    test_rri adc.cs, r0, r0, 1, 100, F_C, 102, F_C
    test_rri adc.cs, r0, r0, 1, 100, 0, 100, 0

    /* addN a, b, c: a = b + (c << N) */
    test_rrr add1, r0, r1, r2, 1, 3, F_ZNCV, 7, F_ZNCV
    test_rri add1, r0, r1, 5, 100, F_ZNCV, 110, F_ZNCV
    test_rri add1, r1, r1, 100, 1000, F_ZNCV, 1200, F_ZNCV
    test_rri add1, r0, r1, 0x40000000, 1, F_ZNCV, 0x80000001, F_ZNCV
    /* The shifted out bits do not set C or V */
    test_rrr add1.f, r0, r1, r2, 0, 0x40000000, F_ZNCV, 0x80000000, F_N
    test_rri add1.eq, r0, r0, 5, 1, F_Z, 11, F_Z
    test_rri add1.eq, r0, r0, 5, 1, 0, 1, 0

    test_rrr add2, r0, r1, r2, 1, 3, F_ZNCV, 13, F_ZNCV
    test_rri add2, r0, r1, 0x10000000, 0, F_ZNCV, 0x40000000, F_ZNCV
    /* C comes from the addition 0xc0000000 + 0x40000000 */
    test_rrr add2.f, r0, r1, r2, 0xc0000000, 0x10000000, F_ZNCV, \
             0, F_Z | F_C
    test_rri add2.cs, r0, r0, 1, 1, F_C, 5, F_C

    test_rrr add3, r0, r1, r2, 1, 3, F_ZNCV, 25, F_ZNCV
    test_rri add3, r0, r1, 7, 4, F_ZNCV, 60, F_ZNCV
    test_rri add3, r1, r1, 100, 0, F_ZNCV, 800, F_ZNCV
    test_rri add3, r0, r1, 0x10000000, 0, F_ZNCV, 0x80000000, F_ZNCV
    test_rri add3.eq, r0, r0, 1, 5, 0, 5, 0

    /* add_s a, b, c */
    test_rrr add_s, r3, r1, r2, 5, 7, F_ZNCV, 12, F_ZNCV
    test_rrr add_s, r12, r1, r2, 100, 23, F_ZNCV, 123, F_ZNCV
    test_rrr add_s, r14, r12, r13, 0x1000, 0x2345, F_ZNCV, 0x3345, F_ZNCV
    test_rrr add_s, r3, r1, r2, 0x40000001, 0x40000000, F_ZNCV, \
             0x80000001, F_ZNCV

    /* add_s b, b, h */
    test_rrr add_s, r1, r1, r6, 0x100, 0x33, F_ZNCV, 0x133, F_ZNCV
    test_rrr add_s, r12, r12, r7, 0x1000, 0x55, F_ZNCV, 0x1055, F_ZNCV
    test_rrr add_s, r1, r1, sp, 0x20, 0x10000, F_ZNCV, 0x10020, F_ZNCV

    /* add_s h, h, s3: gas selects it for -1..6 */
    test_rri add_s, r5, r5, 6, 0x100, F_ZNCV, 0x106, F_ZNCV
    test_rri add_s, r5, r5, -1, 0x100, F_ZNCV, 0xff, F_ZNCV
    test_rri add_s, r5, r5, 0, 0x100, F_ZNCV, 0x100, F_ZNCV
    test_rri add_s, r5, r5, 1, 0, F_ZNCV, 1, F_ZNCV
    test_rri add_s, r1, r1, 1, 0x10, F_ZNCV, 0x11, F_ZNCV
    test_rri add_s, r20, r20, 5, 0x200, F_ZNCV, 0x205, F_ZNCV
    test_rri add_s, sp, sp, 4, 0x10000, F_ZNCV, 0x10004, F_ZNCV

    /* add_s b, b, u7: for r0 and r1, gas selects add_s a, b, u6 if it fits */
    test_rri add_s, r2, r2, 32, 0x10, F_ZNCV, 0x30, F_ZNCV
    test_rri add_s, r1, r1, 127, 0, F_ZNCV, 127, F_ZNCV
    test_rri add_s, r12, r12, 65, 0x1000, F_ZNCV, 0x1041, F_ZNCV

#ifndef __ARCV3__
    /* add_s c, b, u3 */
    test_rri add_s, r2, r1, 0, 100, F_ZNCV, 100, F_ZNCV
    test_rri add_s, r2, r1, 5, 100, F_ZNCV, 105, F_ZNCV
    test_rri add_s, r2, r1, 7, 0xfffffffe, F_ZNCV, 5, F_ZNCV
    test_rri add_s, r13, r12, 4, 0x1000, F_ZNCV, 0x1004, F_ZNCV
#endif

#ifndef __ARCEM__
    /* GAS does not recognize these instructions for ARC EM */
    test_rri add_s, r0, r2, 42, 100, F_ZNCV, 142, F_ZNCV
    test_rri add_s, r1, r12, 63, 0x100, F_ZNCV, 0x13f, F_ZNCV
#endif

    /* add_s b, sp, u7 */
    test_rri ADD_S_SP, r1, sp, 0, 0x10000, F_ZNCV, 0x10000, F_ZNCV
    test_rri ADD_S_SP, r1, sp, 4, 0x10000, F_ZNCV, 0x10004, F_ZNCV
    test_rri ADD_S_SP, r1, sp, 124, 0x10000, F_ZNCV, 0x1007c, F_ZNCV
    test_rri ADD_S_SP, r12, sp, 0x40, 0x10000, F_ZNCV, 0x10040, F_ZNCV

    /* add_s sp, sp, u7 */
    test_rri ADD_S_SP, sp, sp, 8, 0x10000, F_ZNCV, 0x10008, F_ZNCV
    test_rri ADD_S_SP, sp, sp, 16, 0x10000, F_ZNCV, 0x10010, F_ZNCV
    test_rri ADD_S_SP, sp, sp, 124, 0x10000, F_ZNCV, 0x1007c, F_ZNCV

#ifndef __ARCV3__
    /* add_s r0, gp, s11 */
    test_rri add_s, r0, gp, 0, 0x20000, F_ZNCV, 0x20000, F_ZNCV
    test_rri add_s, r0, gp, 4, 0x20000, F_ZNCV, 0x20004, F_ZNCV
    test_rri add_s, r0, gp, -4, 0x20000, F_ZNCV, 0x1fffc, F_ZNCV
    test_rri add_s, r0, gp, 1020, 0x20000, F_ZNCV, 0x203fc, F_ZNCV
    test_rri add_s, r0, gp, -1024, 0x20000, F_ZNCV, 0x1fc00, F_ZNCV
#endif

    /* addN_s b, b, c */
    test_rrr add1_s, r1, r1, r2, 5, 7, F_ZNCV, 19, F_ZNCV
    test_rrr add1_s, r1, r1, r2, 0, 0x40, F_ZNCV, 0x80, F_ZNCV
    test_rrr add1_s, r1, r1, r2, 0, 0x40000000, F_ZNCV, 0x80000000, F_ZNCV
    test_rrr add1_s, r12, r12, r13, 0x10, 0x21, F_ZNCV, 0x52, F_ZNCV
    test_rrr add1_s, r1, r1, r1, 7, 7, F_ZNCV, 21, F_ZNCV

    test_rrr add2_s, r1, r1, r2, 1, 1, F_ZNCV, 5, F_ZNCV
    test_rrr add2_s, r1, r1, r2, 0, 0x100, F_ZNCV, 0x400, F_ZNCV
    test_rrr add2_s, r1, r1, r2, 4, 0x20000000, F_ZNCV, 0x80000004, F_ZNCV
    test_rrr add2_s, r12, r12, r15, 0, 0x10, F_ZNCV, 0x40, F_ZNCV
    test_rrr add2_s, r1, r1, r1, 9, 9, F_ZNCV, 45, F_ZNCV

    test_rrr add3_s, r1, r1, r2, 0, 1, F_ZNCV, 8, F_ZNCV
    test_rrr add3_s, r1, r1, r2, 1, 0x10, F_ZNCV, 0x81, F_ZNCV
    test_rrr add3_s, r1, r1, r2, 0, 0x10000000, F_ZNCV, 0x80000000, F_ZNCV
    test_rrr add3_s, r13, r13, r14, 5, 5, F_ZNCV, 45, F_ZNCV
    test_rrr add3_s, r1, r1, r1, 4, 4, F_ZNCV, 36, F_ZNCV

    test_end
