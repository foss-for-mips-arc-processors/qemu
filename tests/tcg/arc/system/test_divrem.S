/*
 * DIV, DIVU, REM and REMU: all the forms, flags, condition codes, division
 * by zero with STATUS32.DZ = 0 and the signed overflow.
 *
 * With STATUS32.DZ = 0 the result of a division by zero and of the overflow
 * is implementation dependent. QEMU and nSIM give 0. The flags are Z = 0,
 * N = 0, V = 1 and C is kept.
 */

#include "macros.inc"

    test_begin

    /* div a, b, c */
    test_rrr div, r0, r1, r2, 100, 7, F_ZNCV, 14, F_ZNCV
    test_rrr div, r0, r1, r2, -100, 7, F_ZNCV, -14, F_ZNCV
    test_rrr div, r0, r1, r2, 100, -7, F_ZNCV, -14, F_ZNCV
    test_rrr div, r0, r1, r2, -100, -7, F_ZNCV, 14, F_ZNCV
    test_rrr div, r0, r1, r2, 3, 7, F_ZNCV, 0, F_ZNCV
    test_rrr div, r13, r14, r15, 0x7fffffff, 1, 0, 0x7fffffff, 0

    /* div a, b, u6 */
    test_rri div, r0, r1, 10, 105, F_ZNCV, 10, F_ZNCV
    test_rri div, r0, r1, 63, -1000, F_ZNCV, -15, F_ZNCV
    /* div b, b, s12 */
    test_rri div, r1, r1, -3, 100, F_ZNCV, -33, F_ZNCV
    test_rri div, r1, r1, 2000, -100000, F_ZNCV, -50, F_ZNCV
    /* div a, b, limm */
    test_rri div, r0, r1, 0x12345678, 0x7fffffff, F_ZNCV, 7, F_ZNCV
    /* div a, limm, c */
    test_rir div, r0, 0x7fffffff, r2, 0x10000, F_ZNCV, 0x7fff, F_ZNCV

    /* div.f: Z, N and V are updated, C is kept */
    test_rrr div.f, r0, r1, r2, 100, 7, F_ZNCV, 14, F_C
    test_rrr div.f, r0, r1, r2, 100, 7, 0, 14, 0
    test_rrr div.f, r0, r1, r2, 3, 7, 0, 0, F_Z
    test_rrr div.f, r0, r1, r2, 3, 7, F_C | F_V | F_N, 0, F_Z | F_C
    test_rrr div.f, r0, r1, r2, -100, 7, F_ZNCV, -14, F_N | F_C
    test_rrr div.f, r0, r1, r2, -3, 7, F_ZNCV, 0, F_Z | F_C
    test_rri div.f, r0, r1, 10, 105, 0, 10, 0
    test_rri div.f, r1, r1, -3, 100, F_C, -33, F_N | F_C
    test_rri div.f, r0, r1, 0x12345678, 0x7fffffff, F_N | F_V, 7, 0
    test_rir div.f, r0, 0x7fffffff, r2, 0x10000, 0, 0x7fff, 0

    /* div.cc */
    test_rrr div.eq, r1, r1, r2, 100, 7, F_Z, 14, F_Z
    test_rrr div.eq, r1, r1, r2, 100, 7, 0, 100, 0
    test_rri div.ne, r1, r1, 7, 100, 0, 14, 0
    test_rri div.ne, r1, r1, 7, 100, F_Z, 100, F_Z
    test_rri div.eq.f, r1, r1, 7, 100, F_Z | F_C, 14, F_C
    test_rri div.eq.f, r1, r1, 7, 100, F_C, 100, F_C
    test_rrr div.pl.f, r1, r1, r2, -100, 7, 0, -14, F_N
    test_rrr div.mi.f, r1, r1, r2, -100, 7, 0, -100, 0

    /* div by zero with DZ = 0: the result is 0, V = 1, Z = 0, N = 0 */
    test_rrr div, r0, r1, r2, 100, 0, F_ZNCV, 0, F_ZNCV
    test_rrr div.f, r0, r1, r2, 100, 0, 0, 0, F_V
    test_rrr div.f, r0, r1, r2, 100, 0, F_Z | F_N | F_C, 0, F_C | F_V
    test_rri div.f, r0, r1, 0, 100, F_Z, 0, F_V
    test_rrr div.f, r0, r1, r2, 0, 0, 0, 0, F_V
    test_rri div.eq.f, r1, r1, 0, 100, F_Z, 0, F_V
    test_rri div.ne.f, r1, r1, 0, 100, F_Z, 100, F_Z

    /* div overflow: 0x80000000 / -1 */
    test_rrr div, r0, r1, r2, 0x80000000, -1, F_ZNCV, 0, F_ZNCV
    test_rrr div.f, r0, r1, r2, 0x80000000, -1, F_Z | F_N, 0, F_V
    test_rri div.f, r0, r1, -1, 0x80000000, F_C, 0, F_C | F_V
    test_rrr div.f, r0, r1, r2, 0x80000000, 1, 0, 0x80000000, F_N
    test_rrr div.f, r0, r1, r2, 0x80000001, -1, 0, 0x7fffffff, 0
    test_rrr div.f, r0, r1, r2, 0x7fffffff, -1, 0, 0x80000001, F_N

    /* divu a, b, c */
    test_rrr divu, r0, r1, r2, 100, 7, F_ZNCV, 14, F_ZNCV
    test_rrr divu, r0, r1, r2, -100, 7, F_ZNCV, 0x24924916, F_ZNCV
    test_rrr divu, r0, r1, r2, 100, -7, F_ZNCV, 0, F_ZNCV
    test_rrr divu, r0, r1, r2, 0x80000000, -1, F_ZNCV, 0, F_ZNCV
    test_rrr divu, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 0xffffffff, F_ZNCV
    test_rrr divu, r0, r1, r2, 0xffffffff, 0xffffffff, F_ZNCV, 1, F_ZNCV
    /* divu a, b, u6 */
    test_rri divu, r0, r1, 10, 105, F_ZNCV, 10, F_ZNCV
    test_rri divu, r0, r1, 2, 0xffffffff, F_ZNCV, 0x7fffffff, F_ZNCV
    /* divu b, b, s12 */
    test_rri divu, r1, r1, 100, 100000, F_ZNCV, 1000, F_ZNCV
    test_rri divu, r1, r1, -3, 0xfffffffd, F_ZNCV, 1, F_ZNCV
    /* divu a, b, limm */
    test_rri divu, r0, r1, 0x10000, 0xffffffff, F_ZNCV, 0xffff, F_ZNCV
    /* divu a, limm, c */
    test_rir divu, r0, 0xffffffff, r2, 0x10000, F_ZNCV, 0xffff, F_ZNCV

    /* divu.f: N is always cleared, even for a result with bit 31 set */
    test_rrr divu.f, r0, r1, r2, 100, 7, F_ZNCV, 14, F_C
    test_rrr divu.f, r0, r1, r2, 3, 7, 0, 0, F_Z
    test_rrr divu.f, r0, r1, r2, 0xffffffff, 1, 0, 0xffffffff, 0
    test_rrr divu.f, r0, r1, r2, 0xffffffff, 1, F_N, 0xffffffff, 0
    test_rrr divu.f, r0, r1, r2, 0x80000000, 1, F_ZNCV, 0x80000000, F_C
    test_rri divu.f, r0, r1, 1, 0x80000000, F_V, 0x80000000, 0
    test_rri divu.f, r1, r1, -1, 0x80000000, F_N | F_C, 0, F_Z | F_C
    test_rir divu.f, r0, 0xffffffff, r2, 3, F_N, 0x55555555, 0
    test_rrr divu.eq.f, r1, r1, r2, 100, 7, F_Z, 14, 0
    test_rrr divu.ne.f, r1, r1, r2, 100, 7, F_Z, 100, F_Z
    test_rri divu.ne, r1, r1, 7, 100, 0, 14, 0
    test_rri divu.eq, r1, r1, 7, 100, 0, 100, 0

    /* divu by zero with DZ = 0 */
    test_rrr divu, r0, r1, r2, 100, 0, F_ZNCV, 0, F_ZNCV
    test_rrr divu.f, r0, r1, r2, 100, 0, 0, 0, F_V
    test_rrr divu.f, r0, r1, r2, 100, 0, F_Z | F_N | F_C, 0, F_C | F_V
    test_rri divu.f, r0, r1, 0, 0xffffffff, F_Z, 0, F_V
    test_rri divu.eq.f, r1, r1, 0, 100, F_Z, 0, F_V
    test_rri divu.ne.f, r1, r1, 0, 100, F_Z, 100, F_Z

    /* rem a, b, c: the sign of the remainder is the sign of b */
    test_rrr rem, r0, r1, r2, 100, 7, F_ZNCV, 2, F_ZNCV
    test_rrr rem, r0, r1, r2, -100, 7, F_ZNCV, -2, F_ZNCV
    test_rrr rem, r0, r1, r2, 100, -7, F_ZNCV, 2, F_ZNCV
    test_rrr rem, r0, r1, r2, -100, -7, F_ZNCV, -2, F_ZNCV
    test_rrr rem, r0, r1, r2, 3, 7, F_ZNCV, 3, F_ZNCV
    test_rrr rem, r0, r1, r2, 14, 7, F_ZNCV, 0, F_ZNCV
    test_rrr rem, r13, r14, r15, 0x7fffffff, 0x10000, 0, 0xffff, 0
    /* rem a, b, u6 */
    test_rri rem, r0, r1, 10, 105, F_ZNCV, 5, F_ZNCV
    test_rri rem, r0, r1, 63, -1000, F_ZNCV, -55, F_ZNCV
    /* rem b, b, s12 */
    test_rri rem, r1, r1, -3, 100, F_ZNCV, 1, F_ZNCV
    test_rri rem, r1, r1, 2000, -100001, F_ZNCV, -1, F_ZNCV
    /* rem a, b, limm */
    test_rri rem, r0, r1, 0x12345678, 0x7fffffff, F_ZNCV, 0x91a2b7, F_ZNCV
    /* rem a, limm, c */
    test_rir rem, r0, 0x7fffffff, r2, 0x10000, F_ZNCV, 0xffff, F_ZNCV

    /* rem.f */
    test_rrr rem.f, r0, r1, r2, 100, 7, F_ZNCV, 2, F_C
    test_rrr rem.f, r0, r1, r2, -100, 7, 0, -2, F_N
    test_rrr rem.f, r0, r1, r2, 14, 7, 0, 0, F_Z
    test_rrr rem.f, r0, r1, r2, 14, 7, F_N | F_V | F_C, 0, F_Z | F_C
    test_rri rem.f, r0, r1, 10, 105, F_Z, 5, 0
    test_rri rem.f, r1, r1, -3, 100, F_V, 1, 0
    test_rir rem.f, r0, 0x7fffffff, r2, 0x10000, F_N, 0xffff, 0

    /* rem.cc */
    test_rrr rem.eq, r1, r1, r2, 100, 7, F_Z, 2, F_Z
    test_rrr rem.eq, r1, r1, r2, 100, 7, 0, 100, 0
    test_rri rem.ne, r1, r1, 7, 100, 0, 2, 0
    test_rri rem.ne, r1, r1, 7, 100, F_Z, 100, F_Z
    test_rri rem.mi.f, r1, r1, 7, -100, F_N, -2, F_N
    test_rri rem.mi.f, r1, r1, 7, -100, 0, -100, 0

    /* rem by zero with DZ = 0 */
    test_rrr rem, r0, r1, r2, 100, 0, F_ZNCV, 0, F_ZNCV
    test_rrr rem.f, r0, r1, r2, 100, 0, 0, 0, F_V
    test_rrr rem.f, r0, r1, r2, 100, 0, F_Z | F_N | F_C, 0, F_C | F_V
    test_rri rem.f, r0, r1, 0, 100, F_Z, 0, F_V
    test_rri rem.eq.f, r1, r1, 0, 100, F_Z, 0, F_V
    test_rri rem.ne.f, r1, r1, 0, 100, F_Z, 100, F_Z

    /* rem overflow: 0x80000000 % -1 is not defined for the quotient, V = 1 */
    test_rrr rem, r0, r1, r2, 0x80000000, -1, F_ZNCV, 0, F_ZNCV
    test_rrr rem.f, r0, r1, r2, 0x80000000, -1, F_Z | F_N, 0, F_V
    test_rri rem.f, r0, r1, -1, 0x80000000, F_C, 0, F_C | F_V
    test_rrr rem.f, r0, r1, r2, 0x80000001, -1, 0, 0, F_Z
    test_rrr rem.f, r0, r1, r2, 0x80000000, 1, 0, 0, F_Z

    /* remu a, b, c */
    test_rrr remu, r0, r1, r2, 100, 7, F_ZNCV, 2, F_ZNCV
    test_rrr remu, r0, r1, r2, -100, 7, F_ZNCV, 2, F_ZNCV
    test_rrr remu, r0, r1, r2, 100, -7, F_ZNCV, 100, F_ZNCV
    test_rrr remu, r0, r1, r2, 0x80000000, -1, F_ZNCV, 0x80000000, F_ZNCV
    test_rrr remu, r0, r1, r2, 0xffffffff, 0x10000, F_ZNCV, 0xffff, F_ZNCV
    /* remu a, b, u6 */
    test_rri remu, r0, r1, 10, 105, F_ZNCV, 5, F_ZNCV
    test_rri remu, r0, r1, 63, 0xffffffff, F_ZNCV, 3, F_ZNCV
    /* remu b, b, s12 */
    test_rri remu, r1, r1, 100, 100007, F_ZNCV, 7, F_ZNCV
    test_rri remu, r1, r1, -3, 0xfffffffe, F_ZNCV, 1, F_ZNCV
    /* remu a, b, limm */
    test_rri remu, r0, r1, 0x12345678, 0xffffffff, F_ZNCV, 0x123456f, F_ZNCV
    /* remu a, limm, c */
    test_rir remu, r0, 0xffffffff, r2, 0x10000, F_ZNCV, 0xffff, F_ZNCV

    /* remu.f: N is always cleared */
    test_rrr remu.f, r0, r1, r2, 100, 7, F_ZNCV, 2, F_C
    test_rrr remu.f, r0, r1, r2, 14, 7, 0, 0, F_Z
    test_rrr remu.f, r0, r1, r2, 0xffffffff, 0x80000000, F_N, 0x7fffffff, 0
    test_rrr remu.f, r0, r1, r2, 0xfffffffe, 0xffffffff, 0, 0xfffffffe, 0
    test_rrr remu.f, r0, r1, r2, 0xfffffffe, 0xffffffff, F_N | F_V | F_C, 0xfffffffe, F_C
    test_rri remu.f, r1, r1, 100, 100007, F_Z | F_V, 7, 0
    test_rir remu.f, r0, 0xffffffff, r2, 0x10000, F_N, 0xffff, 0
    test_rrr remu.eq.f, r1, r1, r2, 100, 7, F_Z, 2, 0
    test_rrr remu.ne.f, r1, r1, r2, 100, 7, F_Z, 100, F_Z
    test_rri remu.ne, r1, r1, 7, 100, 0, 2, 0
    test_rri remu.eq, r1, r1, 7, 100, 0, 100, 0

    /* remu by zero with DZ = 0 */
    test_rrr remu, r0, r1, r2, 100, 0, F_ZNCV, 0, F_ZNCV
    test_rrr remu.f, r0, r1, r2, 100, 0, 0, 0, F_V
    test_rrr remu.f, r0, r1, r2, 100, 0, F_Z | F_N | F_C, 0, F_C | F_V
    test_rri remu.f, r0, r1, 0, 0xffffffff, F_Z, 0, F_V
    test_rri remu.eq.f, r1, r1, 0, 100, F_Z, 0, F_V
    test_rri remu.ne.f, r1, r1, 0, 100, F_Z, 100, F_Z

    test_end
