/*
 * LSR and LSR_S: logical shift right
 */

#include "macros.inc"

    test_begin

    /* lsr b, c */
    test_rr lsr, r0, r1, 4, F_ZNCV, 2, F_ZNCV
    test_rr lsr, r0, r1, 1, F_ZNCV, 0, F_ZNCV
    test_rr lsr, r0, r1, 0x80000000, F_ZNCV, 0x40000000, F_ZNCV
    test_rr lsr, r0, r1, 0xffffffff, F_ZNCV, 0x7fffffff, F_ZNCV
    test_rr lsr, r1, r1, 0x12345678, F_ZNCV, 0x091a2b3c, F_ZNCV

    /* lsr b, u6 and lsr b, limm */
    test_ri lsr, r0, 16, F_ZNCV, 8, F_ZNCV
    test_ri lsr, r0, 63, F_ZNCV, 31, F_ZNCV
    test_ri lsr, r0, 0x80000000, F_ZNCV, 0x40000000, F_ZNCV
    test_ri lsr, r0, 0x12345678, F_ZNCV, 0x091a2b3c, F_ZNCV

    /* lsr.f b, c */
    test_rr lsr.f, r0, r1, 4, F_ZNCV, 2, F_V
    test_rr lsr.f, r0, r1, 1, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr lsr.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_V
    test_rr lsr.f, r0, r1, 0x80000000, F_ZNCV, 0x40000000, F_V
    test_rr lsr.f, r0, r1, 0x80000001, F_ZNCV, 0x40000000, F_C | F_V
    test_rr lsr.f, r0, r1, 0xffffffff, F_ZNCV, 0x7fffffff, F_C | F_V
    test_rr lsr.f, r0, r1, 1, 0, 0, F_Z | F_C
    test_ri lsr.f, r0, 0x80000001, F_ZNCV, 0x40000000, F_C | F_V

    /* lsr_s b, c */
    test_rr lsr_s, r0, r1, 100, F_ZNCV, 50, F_ZNCV
    test_rr lsr_s, r0, r1, 0x80000000, F_ZNCV, 0x40000000, F_ZNCV
    test_rr lsr_s, r13, r12, 0xfffffffe, F_ZNCV, 0x7fffffff, F_ZNCV

    /* lsr a, b, c */
    test_rrr lsr, r0, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0x12345678, 1, F_ZNCV, 0x091a2b3c, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0x12345678, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0x12345678, 16, F_ZNCV, 0x1234, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0x80000000, 31, F_ZNCV, 1, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0xffffffff, 31, F_ZNCV, 1, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0x80000000, 4, F_ZNCV, 0x08000000, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0xffffffff, 8, F_ZNCV, 0x00ffffff, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0xfffffffe, 8, F_ZNCV, 0x00ffffff, F_ZNCV
    /* Only c & 31 is used */
    test_rrr lsr, r0, r1, r2, 0x12345678, 32, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0x12345678, 33, F_ZNCV, 0x091a2b3c, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0x12345678, 0xffffffff, F_ZNCV, 0, F_ZNCV
    test_rrr lsr, r0, r1, r2, 0x80000000, 0xffffffff, F_ZNCV, 1, F_ZNCV
    /* The destination is a source */
    test_rrr lsr, r5, r5, r6, 0x12345678, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rrr lsr, r6, r5, r6, 0x12345678, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rrr lsr, r5, r5, r5, 4, 4, F_ZNCV, 0, F_ZNCV
    test_rrr lsr, r5, r5, r5, 33, 33, F_ZNCV, 16, F_ZNCV
    test_rrr lsr, r5, r5, r5, 0xfffffffe, 0xfffffffe, F_ZNCV, 3, F_ZNCV

    /* lsr a, b, u6 */
    test_rri lsr, r0, r1, 0, 1, F_ZNCV, 1, F_ZNCV
    test_rri lsr, r0, r1, 4, 0x12345678, F_ZNCV, 0x01234567, F_ZNCV
    test_rri lsr, r0, r1, 31, 0x80000000, F_ZNCV, 1, F_ZNCV
    test_rri lsr, r0, r1, 63, 0x40000000, F_ZNCV, 0, F_ZNCV
    test_rri lsr, r0, r1, 63, 0x80000000, F_ZNCV, 1, F_ZNCV

    /* lsr b, b, s12 */
    test_rri lsr, r1, r1, 100, 0x100, F_ZNCV, 0x10, F_ZNCV
    test_rri lsr, r1, r1, -24, 0x12345678, F_ZNCV, 0x00123456, F_ZNCV
    test_rri lsr, r1, r1, 2047, 0x80000000, F_ZNCV, 1, F_ZNCV

    /* lsr a, b, limm and lsr a, limm, c */
    test_rri lsr, r0, r1, 0xfffffffe, 0x12345678, F_ZNCV, 0, F_ZNCV
    test_rri lsr, r0, r1, 0xfffffffe, 0xc0000000, F_ZNCV, 3, F_ZNCV
    test_rir lsr, r0, 0x12345678, r2, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rir lsr, r0, 0x80000000, r2, 1, F_ZNCV, 0x40000000, F_ZNCV

    /* lsr.f a, b, c: N is set only if the shift is 0 */
    test_rrr lsr.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z | F_V
    test_rrr lsr.f, r0, r1, r2, 1, 1, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr lsr.f, r0, r1, r2, 0x80, 8, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr lsr.f, r0, r1, r2, 0x7fffffff, 31, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr lsr.f, r0, r1, r2, 0, 5, F_ZNCV, 0, F_Z | F_V
    test_rrr lsr.f, r0, r1, r2, 0x80000000, 31, F_ZNCV, 1, F_V
    test_rrr lsr.f, r0, r1, r2, 0x80000000, 1, F_ZNCV, 0x40000000, F_V
    test_rrr lsr.f, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 0x7fffffff, F_C | F_V
    test_rrr lsr.f, r0, r1, r2, 0x40000001, 4, F_ZNCV, 0x04000000, F_V
    test_rrr lsr.f, r0, r1, r2, 0xffffffff, 4, F_ZNCV, 0x0fffffff, F_C | F_V
    /* C is the last bit shifted out, not any of them */
    test_rrr lsr.f, r0, r1, r2, 0xc0000000, 2, F_ZNCV, 0x30000000, F_V
    test_rrr lsr.f, r0, r1, r2, 0xc0000003, 2, F_ZNCV, 0x30000000, F_C | F_V
    test_rrr lsr.f, r0, r1, r2, 0xfffffffe, 8, F_ZNCV, 0x00ffffff, F_C | F_V
    test_rrr lsr.f, r0, r1, r2, 0x12345678, 8, F_ZNCV, 0x00123456, F_V
    test_rrr lsr.f, r0, r1, r2, 0xffffffff, 31, F_ZNCV, 1, F_C | F_V
    test_rrr lsr.f, r0, r1, r2, 0x80000001, 31, F_ZNCV, 1, F_V
    /* A shift of 0 clears C */
    test_rrr lsr.f, r0, r1, r2, 0xffffffff, 0, F_ZNCV, 0xffffffff, F_N | F_V
    test_rrr lsr.f, r0, r1, r2, 0x80000000, 0, F_ZNCV, 0x80000000, F_N | F_V
    test_rrr lsr.f, r0, r1, r2, 0x80000000, 32, F_ZNCV, 0x80000000, F_N | F_V
    test_rrr lsr.f, r0, r1, r2, 0x12345678, 4, 0, 0x01234567, F_C
    test_rrr lsr.f, r8, r8, r9, 1, 1, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri lsr.f, r0, r1, 4, 0xffffffff, F_ZNCV, 0x0fffffff, F_C | F_V
    test_rri lsr.f, r0, r1, 2, 0xc0000000, F_ZNCV, 0x30000000, F_V

    /* lsr.cc b, b, c and lsr.cc b, b, u6 */
    test_rrr lsr.eq, r1, r1, r2, 0x12345678, 4, F_Z, 0x01234567, F_Z
    test_rrr lsr.eq, r1, r1, r2, 0x12345678, 4, 0, 0x12345678, 0
    test_rrr lsr.ne, r1, r1, r2, 0x80000000, 1, 0, 0x40000000, 0
    test_rrr lsr.ne, r1, r1, r2, 0x80000000, 1, F_Z, 0x80000000, F_Z
    test_rri lsr.eq, r1, r1, 4, 0x12345678, F_Z, 0x01234567, F_Z
    test_rri lsr.eq, r1, r1, 4, 0x12345678, 0, 0x12345678, 0
    test_rrr lsr.eq.f, r1, r1, r2, 0xffffffff, 4, 0, 0xffffffff, 0
    test_rrr lsr.eq.f, r1, r1, r2, 0xffffffff, 4, F_Z, 0x0fffffff, F_C

    /* lsr_s b, b, c */
    test_rrr lsr_s, r1, r1, r2, 0x12345678, 4, F_ZNCV, 0x01234567, F_ZNCV
    test_rrr lsr_s, r1, r1, r2, 0x80000000, 31, F_ZNCV, 1, F_ZNCV
    test_rrr lsr_s, r1, r1, r2, 0xdeadbeef, 0, F_ZNCV, 0xdeadbeef, F_ZNCV
    test_rrr lsr_s, r1, r1, r1, 2, 2, F_ZNCV, 0, F_ZNCV
    test_rrr lsr_s, r12, r12, r13, 0xffffff00, 8, F_ZNCV, 0x00ffffff, F_ZNCV

    /* lsr_s b, b, u5 */
    test_rri lsr_s, r1, r1, 0, 0x12345678, F_ZNCV, 0x12345678, F_ZNCV
    test_rri lsr_s, r1, r1, 1, 0x80000000, F_ZNCV, 0x40000000, F_ZNCV
    test_rri lsr_s, r1, r1, 31, 0x80000000, F_ZNCV, 1, F_ZNCV
    test_rri lsr_s, r1, r1, 16, 0xffff0000, F_ZNCV, 0xffff, F_ZNCV
    test_rri lsr_s, r12, r12, 4, 0xff, F_ZNCV, 0xf, F_ZNCV
    test_rri lsr_s, r1, r1, 5, 0x40000000, 0, 0x02000000, 0

    test_end
