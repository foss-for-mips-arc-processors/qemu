/*
 * ASR and ASR_S: arithmetic shift right
 */

#include "macros.inc"

    test_begin

    /* asr b, c */
    test_rr asr, r0, r1, 4, F_ZNCV, 2, F_ZNCV
    test_rr asr, r0, r1, 1, F_ZNCV, 0, F_ZNCV
    test_rr asr, r0, r1, 0x80000000, F_ZNCV, 0xc0000000, F_ZNCV
    test_rr asr, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr asr, r0, r1, 0x80000001, F_ZNCV, 0xc0000000, F_ZNCV
    test_rr asr, r1, r1, 0x12345678, F_ZNCV, 0x091a2b3c, F_ZNCV

    /* asr b, u6 and asr b, limm */
    test_ri asr, r0, 8, F_ZNCV, 4, F_ZNCV
    test_ri asr, r0, 7, F_ZNCV, 3, F_ZNCV
    test_ri asr, r0, 0x80000000, F_ZNCV, 0xc0000000, F_ZNCV
    test_ri asr, r0, 0x12345678, F_ZNCV, 0x091a2b3c, F_ZNCV

    /* asr.f b, c */
    test_rr asr.f, r0, r1, 4, F_ZNCV, 2, F_V
    test_rr asr.f, r0, r1, 1, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr asr.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_V
    test_rr asr.f, r0, r1, 0x80000000, F_ZNCV, 0xc0000000, F_N | F_V
    test_rr asr.f, r0, r1, 0x80000001, F_ZNCV, 0xc0000000, F_N | F_C | F_V
    test_rr asr.f, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_N | F_C | F_V
    test_rr asr.f, r0, r1, 1, 0, 0, F_Z | F_C
    test_ri asr.f, r0, 0x80000001, F_ZNCV, 0xc0000000, F_N | F_C | F_V

    /* asr_s b, c */
    test_rr asr_s, r0, r1, 100, F_ZNCV, 50, F_ZNCV
    test_rr asr_s, r0, r1, 0xfffffffe, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr asr_s, r13, r12, 0x80000002, F_ZNCV, 0xc0000001, F_ZNCV

    /* asr a, b, c */
    test_rrr asr, r0, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x12345678, 1, F_ZNCV, 0x091a2b3c, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x12345678, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x12345678, 16, F_ZNCV, 0x1234, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x7fffffff, 31, F_ZNCV, 0, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x80000000, 1, F_ZNCV, 0xc0000000, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x80000000, 4, F_ZNCV, 0xf8000000, F_ZNCV
    test_rrr asr, r0, r1, r2, 0xffffffff, 8, F_ZNCV, 0xffffffff, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x80000001, 1, F_ZNCV, 0xc0000000, F_ZNCV
    test_rrr asr, r0, r1, r2, 0xfffffffe, 8, F_ZNCV, 0xffffffff, F_ZNCV
    /* Only c & 31 is used */
    test_rrr asr, r0, r1, r2, 0x12345678, 32, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x12345678, 33, F_ZNCV, 0x091a2b3c, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x12345678, 0xffffffff, F_ZNCV, 0, F_ZNCV
    test_rrr asr, r0, r1, r2, 0x80000000, 0xffffffff, F_ZNCV, \
             0xffffffff, F_ZNCV
    /* The destination is a source */
    test_rrr asr, r5, r5, r6, 0x12345678, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rrr asr, r6, r5, r6, 0x12345678, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rrr asr, r5, r5, r5, 4, 4, F_ZNCV, 0, F_ZNCV
    test_rrr asr, r5, r5, r5, 33, 33, F_ZNCV, 16, F_ZNCV
    test_rrr asr, r5, r5, r5, 0xfffffffe, 0xfffffffe, F_ZNCV, \
             0xffffffff, F_ZNCV

    /* asr a, b, u6 */
    test_rri asr, r0, r1, 0, 1, F_ZNCV, 1, F_ZNCV
    test_rri asr, r0, r1, 4, 0x12345678, F_ZNCV, 0x01234567, F_ZNCV
    test_rri asr, r0, r1, 31, 0x80000000, F_ZNCV, 0xffffffff, F_ZNCV
    test_rri asr, r0, r1, 63, 0x40000000, F_ZNCV, 0, F_ZNCV

    /* asr b, b, s12 */
    test_rri asr, r1, r1, 100, 0x100, F_ZNCV, 0x10, F_ZNCV
    test_rri asr, r1, r1, -24, 0x12345678, F_ZNCV, 0x00123456, F_ZNCV
    test_rri asr, r1, r1, 2047, 0x80000000, F_ZNCV, 0xffffffff, F_ZNCV

    /* asr a, b, limm and asr a, limm, c */
    test_rri asr, r0, r1, 0xfffffffe, 0x12345678, F_ZNCV, 0, F_ZNCV
    test_rri asr, r0, r1, 0xfffffffe, 0xc0000000, F_ZNCV, 0xffffffff, F_ZNCV
    test_rir asr, r0, 0x12345678, r2, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rir asr, r0, 0x80000000, r2, 1, F_ZNCV, 0xc0000000, F_ZNCV

    /* asr.f a, b, c */
    test_rrr asr.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z | F_V
    test_rrr asr.f, r0, r1, r2, 1, 1, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr asr.f, r0, r1, r2, 0x80, 8, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr asr.f, r0, r1, r2, 0x7fffffff, 31, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr asr.f, r0, r1, r2, 0, 5, F_ZNCV, 0, F_Z | F_V
    test_rrr asr.f, r0, r1, r2, 0x80000000, 1, F_ZNCV, 0xc0000000, F_N | F_V
    test_rrr asr.f, r0, r1, r2, 0x80000001, 1, F_ZNCV, \
             0xc0000000, F_N | F_C | F_V
    test_rrr asr.f, r0, r1, r2, 0x80000000, 31, F_ZNCV, 0xffffffff, F_N | F_V
    test_rrr asr.f, r0, r1, r2, 0x40000001, 4, F_ZNCV, 0x04000000, F_V
    test_rrr asr.f, r0, r1, r2, 0xffffffff, 4, F_ZNCV, \
             0xffffffff, F_N | F_C | F_V
    /* C is the last bit shifted out, not any of them */
    test_rrr asr.f, r0, r1, r2, 0xc0000000, 2, F_ZNCV, 0xf0000000, F_N | F_V
    test_rrr asr.f, r0, r1, r2, 0xc0000003, 2, F_ZNCV, \
             0xf0000000, F_N | F_C | F_V
    test_rrr asr.f, r0, r1, r2, 0xfffffffe, 8, F_ZNCV, \
             0xffffffff, F_N | F_C | F_V
    test_rrr asr.f, r0, r1, r2, 0x12345678, 8, F_ZNCV, 0x00123456, F_V
    test_rrr asr.f, r0, r1, r2, 0xffffffff, 31, F_ZNCV, \
             0xffffffff, F_N | F_C | F_V
    test_rrr asr.f, r0, r1, r2, 0x80000001, 31, F_ZNCV, 0xffffffff, F_N | F_V
    /* A shift of 0 clears C */
    test_rrr asr.f, r0, r1, r2, 0xffffffff, 0, F_ZNCV, 0xffffffff, F_N | F_V
    test_rrr asr.f, r0, r1, r2, 0xffffffff, 32, F_ZNCV, 0xffffffff, F_N | F_V
    test_rrr asr.f, r0, r1, r2, 0x12345678, 4, 0, 0x01234567, F_C
    test_rrr asr.f, r8, r8, r9, 1, 1, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri asr.f, r0, r1, 4, 0xffffffff, F_ZNCV, \
             0xffffffff, F_N | F_C | F_V
    test_rri asr.f, r0, r1, 2, 0xc0000000, F_ZNCV, 0xf0000000, F_N | F_V

    /* asr.cc b, b, c and asr.cc b, b, u6 */
    test_rrr asr.eq, r1, r1, r2, 0x12345678, 4, F_Z, 0x01234567, F_Z
    test_rrr asr.eq, r1, r1, r2, 0x12345678, 4, 0, 0x12345678, 0
    test_rrr asr.ne, r1, r1, r2, 0x80000000, 1, 0, 0xc0000000, 0
    test_rrr asr.ne, r1, r1, r2, 0x80000000, 1, F_Z, 0x80000000, F_Z
    test_rri asr.eq, r1, r1, 4, 0x12345678, F_Z, 0x01234567, F_Z
    test_rri asr.eq, r1, r1, 4, 0x12345678, 0, 0x12345678, 0
    test_rrr asr.eq.f, r1, r1, r2, 0xffffffff, 4, 0, 0xffffffff, 0
    test_rrr asr.eq.f, r1, r1, r2, 0xffffffff, 4, F_Z, 0xffffffff, F_N | F_C

#ifndef __ARCV3__
    /* asr_s c, b, u3 */
    test_rri asr_s, r2, r1, 0, 0x12345678, F_ZNCV, 0x12345678, F_ZNCV
    test_rri asr_s, r2, r1, 4, 0x12345678, F_ZNCV, 0x01234567, F_ZNCV
    test_rri asr_s, r3, r1, 7, 0x80000000, F_ZNCV, 0xff000000, F_ZNCV
    test_rri asr_s, r13, r12, 1, 0x80000000, F_ZNCV, 0xc0000000, F_ZNCV
    test_rri asr_s, r14, r12, 4, 0xff, F_ZNCV, 0xf, F_ZNCV
    test_rri asr_s, r15, r0, 4, 0xffff0000, F_ZNCV, 0xfffff000, F_ZNCV
#endif

    /* asr_s b, b, c */
    test_rrr asr_s, r1, r1, r2, 0x12345678, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rrr asr_s, r1, r1, r2, 0x80000000, 31, F_ZNCV, 0xffffffff, F_ZNCV
    test_rrr asr_s, r1, r1, r2, 0xdeadbeef, 0, F_ZNCV, 0xdeadbeef, F_ZNCV
    test_rrr asr_s, r1, r1, r1, 2, 2, F_ZNCV, 0, F_ZNCV
    test_rrr asr_s, r12, r12, r13, 0xffffff00, 8, F_ZNCV, 0xffffffff, F_ZNCV

    /* asr_s b, b, u5: values above 7 do not fit asr_s c, b, u3 */
    test_rri asr_s, r1, r1, 31, 0x80000000, F_ZNCV, 0xffffffff, F_ZNCV
    test_rri asr_s, r1, r1, 16, 0xffff0000, F_ZNCV, 0xffffffff, F_ZNCV
    test_rri asr_s, r12, r12, 8, 0xff00, F_ZNCV, 0xff, F_ZNCV
    test_rri asr_s, r1, r1, 8, 0x80000000, 0, 0xff800000, 0

    test_end
