/*
 * DIVL, DIVUL, REML and REMUL: all the forms, the F bit, flags, condition
 * codes, division by zero with STATUS32.DZ = 0 and the signed overflow. The
 * checks are the same as in test_divrem.S, with 64-bit operands.
 *
 * With STATUS32.DZ = 0 the result of a division by zero and of the overflow
 * is implementation dependent. QEMU and nSIM give 0. The flags are Z = 0,
 * N = 0, V = 1 and C is kept.
 */

#include "macros.inc"

#define POISON64 0xdeadbeefcafef00d
#define MIN64    0x8000000000000000
#define MAX64    0x7fffffffffffffff
#define ALL1     0xffffffffffffffff

/*
 * Load a 64-bit constant: GAS truncates the LIMM of movl to 32 bits. r20
 * is a scratch register.
 */
.macro movq reg, val
    movl    \reg, ((\val) >> 32) & 0xffffffff
    asll    \reg, \reg, 32
    mov     r20, (\val) & 0xffffffff
    orl     \reg, \reg, r20
.endm

/* Fail if the 64-bit \reg is not \val */
.macro check64 reg, val
    movq    r21, \val
    cmpl    \reg, r21
    bl.ne   fail
.endm

/* insn d, b, c with 64-bit values */
.macro test64_rrr insn, d, b, c, bval, cval, fin, res, fout
    movq    \d, POISON64
    movq    \b, \bval
    movq    \c, \cval
    set_flags \fin
    \insn   \d, \b, \c
    check_flags \fout
    check64 \d, \res
.endm

/* insn d, b, imm: imm is u6, s12 or a LIMM */
.macro test64_rri insn, d, b, imm, bval, fin, res, fout
    movq    \d, POISON64
    movq    \b, \bval
    set_flags \fin
    \insn   \d, \b, \imm
    check_flags \fout
    check64 \d, \res
.endm

/* insn d, imm, c: imm is a LIMM in the b operand */
.macro test64_rir insn, d, imm, c, cval, fin, res, fout
    movq    \d, POISON64
    movq    \c, \cval
    set_flags \fin
    \insn   \d, \imm, \c
    check_flags \fout
    check64 \d, \res
.endm

    test_begin

    /* divl a, b, c */
    test64_rrr divl, r0, r1, r2, 100, 7, F_ZNCV, 14, F_ZNCV
    test64_rrr divl, r0, r1, r2, -100, 7, F_ZNCV, -14, F_ZNCV
    test64_rrr divl, r0, r1, r2, 100, -7, F_ZNCV, -14, F_ZNCV
    test64_rrr divl, r0, r1, r2, -100, -7, F_ZNCV, 14, F_ZNCV
    test64_rrr divl, r0, r1, r2, 3, 7, F_ZNCV, 0, F_ZNCV
    test64_rrr divl, r0, r1, r2, 0x123456789abcdef0, 0x10000, F_ZNCV, 0x123456789abc, F_ZNCV
    test64_rrr divl, r0, r1, r2, 0x100000000, 0x10, F_ZNCV, 0x10000000, F_ZNCV
    test64_rrr divl, r0, r1, r2, 0x8000000000000000, 2, F_ZNCV, 0xc000000000000000, F_ZNCV
    test64_rrr divl, r13, r14, r15, MAX64, 1, 0, MAX64, 0
    /* divl a, b, u6 */
    test64_rri divl, r0, r1, 10, 105, F_ZNCV, 10, F_ZNCV
    test64_rri divl, r0, r1, 63, -1000, F_ZNCV, -15, F_ZNCV
    test64_rri divl, r0, r1, 2, 0x100000000, F_ZNCV, 0x80000000, F_ZNCV
    /* divl b, b, s12 */
    test64_rri divl, r1, r1, -3, 100, F_ZNCV, -33, F_ZNCV
    test64_rri divl, r1, r1, 2000, -100000, F_ZNCV, -50, F_ZNCV
    /* divl a, b, limm: the LIMM is sign-extended to 64 bits */
    test64_rri divl, r0, r1, 0x12345678, 0x123456780000, F_ZNCV, 0x10000, F_ZNCV
    test64_rri divl, r0, r1, -2, 0x100000000, F_ZNCV, 0xffffffff80000000, F_ZNCV
    /* divl a, limm, c */
    test64_rir divl, r0, 0x7fffffff, r2, 0x10000, F_ZNCV, 0x7fff, F_ZNCV
    test64_rir divl, r0, -4, r2, 2, F_ZNCV, -2, F_ZNCV

    /* divl.f */
    test64_rrr divl.f, r0, r1, r2, 100, 7, F_ZNCV, 14, F_C
    test64_rrr divl.f, r0, r1, r2, 100, 7, 0, 14, 0
    test64_rrr divl.f, r0, r1, r2, 3, 7, 0, 0, F_Z
    test64_rrr divl.f, r0, r1, r2, 3, 7, F_C | F_V | F_N, 0, F_Z | F_C
    test64_rrr divl.f, r0, r1, r2, -100, 7, F_ZNCV, -14, F_N | F_C
    test64_rrr divl.f, r0, r1, r2, -3, 7, F_ZNCV, 0, F_Z | F_C
    /* the result has bit 31 set, but bit 63 clear, and the other way round */
    test64_rrr divl.f, r0, r1, r2, 0x100000000, 1, F_N, 0x100000000, 0
    test64_rrr divl.f, r0, r1, r2, 0x80000000, 1, F_N, 0x80000000, 0
    test64_rrr divl.f, r0, r1, r2, MIN64, 1, 0, MIN64, F_N
    test64_rrr divl.f, r0, r1, r2, 0x100000000, 0x100000000, F_Z, 1, 0
    test64_rrr divl.f, r0, r1, r2, 0x100000000, 0x200000000, 0, 0, F_Z
    test64_rri divl.f, r0, r1, 10, 105, 0, 10, 0
    test64_rri divl.f, r1, r1, -3, 100, F_C, -33, F_N | F_C
    test64_rri divl.f, r0, r1, 0x12345678, 0x123456780000, F_N | F_V, 0x10000, 0
    test64_rir divl.f, r0, 0x7fffffff, r2, 0x10000, 0, 0x7fff, 0

    /* divl.cc */
    test64_rrr divl.eq, r1, r1, r2, 100, 7, F_Z, 14, F_Z
    test64_rrr divl.eq, r1, r1, r2, 100, 7, 0, 100, 0
    test64_rri divl.ne, r1, r1, 7, 100, 0, 14, 0
    test64_rri divl.ne, r1, r1, 7, 100, F_Z, 100, F_Z
    test64_rri divl.eq.f, r1, r1, 7, 100, F_Z | F_C, 14, F_C
    test64_rri divl.eq.f, r1, r1, 7, 100, F_C, 100, F_C
    test64_rrr divl.pl.f, r1, r1, r2, -100, 7, 0, -14, F_N
    test64_rrr divl.mi.f, r1, r1, r2, -100, 7, 0, -100, 0

    /* divl by zero with DZ = 0 */
    test64_rrr divl, r0, r1, r2, 100, 0, F_ZNCV, 0, F_ZNCV
    test64_rrr divl.f, r0, r1, r2, 100, 0, 0, 0, F_V
    test64_rrr divl.f, r0, r1, r2, 100, 0, F_Z | F_N | F_C, 0, F_C | F_V
    /* only the low 32 bits of the divisor are zero */
    test64_rrr divl.f, r0, r1, r2, 0x300000000, 0x100000000, 0, 3, 0
    test64_rri divl.f, r0, r1, 0, 100, F_Z, 0, F_V
    test64_rri divl.eq.f, r1, r1, 0, 100, F_Z, 0, F_V
    test64_rri divl.ne.f, r1, r1, 0, 100, F_Z, 100, F_Z

    /* divl overflow: MIN64 / -1 */
    test64_rrr divl, r0, r1, r2, MIN64, -1, F_ZNCV, 0, F_ZNCV
    test64_rrr divl.f, r0, r1, r2, MIN64, -1, F_Z | F_N, 0, F_V
    test64_rri divl.f, r0, r1, -1, MIN64, F_C, 0, F_C | F_V
    test64_rrr divl.f, r0, r1, r2, MIN64 + 1, -1, 0, MAX64, 0
    test64_rrr divl.f, r0, r1, r2, MAX64, -1, 0, MIN64 + 1, F_N
    /* 0x80000000 is not the 64-bit minimum */
    test64_rrr divl.f, r0, r1, r2, 0x80000000, -1, 0, 0xffffffff80000000, F_N

    /* divul */
    test64_rrr divul, r0, r1, r2, 100, 7, F_ZNCV, 14, F_ZNCV
    test64_rrr divul, r0, r1, r2, -100, 7, F_ZNCV, 0x2492492492492484, F_ZNCV
    test64_rrr divul, r0, r1, r2, 100, -7, F_ZNCV, 0, F_ZNCV
    test64_rrr divul, r0, r1, r2, MIN64, -1, F_ZNCV, 0, F_ZNCV
    test64_rrr divul, r0, r1, r2, ALL1, 1, F_ZNCV, ALL1, F_ZNCV
    test64_rrr divul, r0, r1, r2, ALL1, ALL1, F_ZNCV, 1, F_ZNCV
    test64_rri divul, r0, r1, 10, 105, F_ZNCV, 10, F_ZNCV
    test64_rri divul, r0, r1, 2, ALL1, F_ZNCV, MAX64, F_ZNCV
    test64_rri divul, r1, r1, 100, 100000, F_ZNCV, 1000, F_ZNCV
    test64_rri divul, r1, r1, -3, 0xfffffffffffffffd, F_ZNCV, 1, F_ZNCV
    test64_rri divul, r0, r1, 0x10000, ALL1, F_ZNCV, 0xffffffffffff, F_ZNCV
    test64_rir divul, r0, 0x7fffffff, r2, 0x10000, F_ZNCV, 0x7fff, F_ZNCV

    /* divul.f: N is always cleared */
    test64_rrr divul.f, r0, r1, r2, 100, 7, F_ZNCV, 14, F_C
    test64_rrr divul.f, r0, r1, r2, 3, 7, 0, 0, F_Z
    test64_rrr divul.f, r0, r1, r2, ALL1, 1, 0, ALL1, 0
    test64_rrr divul.f, r0, r1, r2, ALL1, 1, F_N, ALL1, 0
    test64_rrr divul.f, r0, r1, r2, MIN64, 1, F_ZNCV, MIN64, F_C
    test64_rri divul.f, r0, r1, 1, MIN64, F_V, MIN64, 0
    test64_rri divul.f, r1, r1, -1, MIN64, F_N | F_C, 0, F_Z | F_C
    test64_rrr divul.eq.f, r1, r1, r2, 100, 7, F_Z, 14, 0
    test64_rrr divul.ne.f, r1, r1, r2, 100, 7, F_Z, 100, F_Z
    test64_rri divul.ne, r1, r1, 7, 100, 0, 14, 0
    test64_rri divul.eq, r1, r1, 7, 100, 0, 100, 0
    test64_rrr divul, r0, r1, r2, 100, 0, F_ZNCV, 0, F_ZNCV
    test64_rrr divul.f, r0, r1, r2, 100, 0, 0, 0, F_V
    test64_rrr divul.f, r0, r1, r2, 100, 0, F_Z | F_N | F_C, 0, F_C | F_V
    test64_rri divul.f, r0, r1, 0, ALL1, F_Z, 0, F_V
    test64_rri divul.eq.f, r1, r1, 0, 100, F_Z, 0, F_V
    test64_rri divul.ne.f, r1, r1, 0, 100, F_Z, 100, F_Z

    /* reml: the sign of the remainder is the sign of b */
    test64_rrr reml, r0, r1, r2, 100, 7, F_ZNCV, 2, F_ZNCV
    test64_rrr reml, r0, r1, r2, -100, 7, F_ZNCV, -2, F_ZNCV
    test64_rrr reml, r0, r1, r2, 100, -7, F_ZNCV, 2, F_ZNCV
    test64_rrr reml, r0, r1, r2, -100, -7, F_ZNCV, -2, F_ZNCV
    test64_rrr reml, r0, r1, r2, 3, 7, F_ZNCV, 3, F_ZNCV
    test64_rrr reml, r0, r1, r2, 14, 7, F_ZNCV, 0, F_ZNCV
    test64_rrr reml, r0, r1, r2, 0x123456789abcdef0, 0x100000000, F_ZNCV, 0x9abcdef0, F_ZNCV
    test64_rrr reml, r13, r14, r15, MAX64, 0x10000, 0, 0xffff, 0
    test64_rri reml, r0, r1, 10, 105, F_ZNCV, 5, F_ZNCV
    test64_rri reml, r0, r1, 63, -1000, F_ZNCV, -55, F_ZNCV
    test64_rri reml, r1, r1, -3, 100, F_ZNCV, 1, F_ZNCV
    test64_rri reml, r1, r1, 2000, -100001, F_ZNCV, -1, F_ZNCV
    test64_rri reml, r0, r1, 0x12345678, 0x123456789abc, F_ZNCV, 0x9abc, F_ZNCV
    test64_rir reml, r0, 0x7fffffff, r2, 0x10000, F_ZNCV, 0xffff, F_ZNCV
    test64_rrr reml.f, r0, r1, r2, 100, 7, F_ZNCV, 2, F_C
    test64_rrr reml.f, r0, r1, r2, -100, 7, 0, -2, F_N
    test64_rrr reml.f, r0, r1, r2, 14, 7, 0, 0, F_Z
    test64_rrr reml.f, r0, r1, r2, 14, 7, F_N | F_V | F_C, 0, F_Z | F_C
    /* bit 63 of the remainder, not bit 31 */
    test64_rrr reml.f, r0, r1, r2, 0x180000000, 0x100000000, 0, 0x80000000, 0
    test64_rrr reml.f, r0, r1, r2, -0x180000000, 0x100000000, 0, 0xffffffff80000000, F_N
    test64_rri reml.f, r0, r1, 10, 105, F_Z, 5, 0
    test64_rri reml.f, r1, r1, -3, 100, F_V, 1, 0
    test64_rir reml.f, r0, 0x7fffffff, r2, 0x10000, F_N, 0xffff, 0
    test64_rrr reml.eq, r1, r1, r2, 100, 7, F_Z, 2, F_Z
    test64_rrr reml.eq, r1, r1, r2, 100, 7, 0, 100, 0
    test64_rri reml.ne, r1, r1, 7, 100, 0, 2, 0
    test64_rri reml.ne, r1, r1, 7, 100, F_Z, 100, F_Z
    test64_rri reml.mi.f, r1, r1, 7, -100, F_N, -2, F_N
    test64_rri reml.mi.f, r1, r1, 7, -100, 0, -100, 0
    test64_rrr reml, r0, r1, r2, 100, 0, F_ZNCV, 0, F_ZNCV
    test64_rrr reml.f, r0, r1, r2, 100, 0, 0, 0, F_V
    test64_rrr reml.f, r0, r1, r2, 100, 0, F_Z | F_N | F_C, 0, F_C | F_V
    test64_rri reml.f, r0, r1, 0, 100, F_Z, 0, F_V
    test64_rri reml.eq.f, r1, r1, 0, 100, F_Z, 0, F_V
    test64_rri reml.ne.f, r1, r1, 0, 100, F_Z, 100, F_Z
    test64_rrr reml, r0, r1, r2, MIN64, -1, F_ZNCV, 0, F_ZNCV
    test64_rrr reml.f, r0, r1, r2, MIN64, -1, F_Z | F_N, 0, F_V
    test64_rri reml.f, r0, r1, -1, MIN64, F_C, 0, F_C | F_V
    test64_rrr reml.f, r0, r1, r2, MIN64 + 1, -1, 0, 0, F_Z
    test64_rrr reml.f, r0, r1, r2, MIN64, 1, 0, 0, F_Z

    /* remul */
    test64_rrr remul, r0, r1, r2, 100, 7, F_ZNCV, 2, F_ZNCV
    test64_rrr remul, r0, r1, r2, 100, -7, F_ZNCV, 100, F_ZNCV
    test64_rrr remul, r0, r1, r2, MIN64, -1, F_ZNCV, MIN64, F_ZNCV
    test64_rrr remul, r0, r1, r2, ALL1, 0x10000, F_ZNCV, 0xffff, F_ZNCV
    test64_rri remul, r0, r1, 10, 105, F_ZNCV, 5, F_ZNCV
    test64_rri remul, r0, r1, 63, ALL1, F_ZNCV, 0xf, F_ZNCV
    test64_rri remul, r1, r1, 100, 100007, F_ZNCV, 7, F_ZNCV
    test64_rri remul, r1, r1, -3, 0xfffffffffffffffe, F_ZNCV, 1, F_ZNCV
    test64_rri remul, r0, r1, 0x12345678, ALL1, F_ZNCV, 0x9abce37, F_ZNCV
    test64_rir remul, r0, 0x7fffffff, r2, 0x10000, F_ZNCV, 0xffff, F_ZNCV
    test64_rrr remul.f, r0, r1, r2, 100, 7, F_ZNCV, 2, F_C
    test64_rrr remul.f, r0, r1, r2, 14, 7, 0, 0, F_Z
    test64_rrr remul.f, r0, r1, r2, ALL1, MIN64, F_N, MAX64, 0
    test64_rrr remul.f, r0, r1, r2, ALL1 - 1, ALL1, F_N | F_V | F_C, ALL1 - 1, F_C
    test64_rri remul.f, r1, r1, 100, 100007, F_Z | F_V, 7, 0
    test64_rrr remul.eq.f, r1, r1, r2, 100, 7, F_Z, 2, 0
    test64_rrr remul.ne.f, r1, r1, r2, 100, 7, F_Z, 100, F_Z
    test64_rri remul.ne, r1, r1, 7, 100, 0, 2, 0
    test64_rri remul.eq, r1, r1, 7, 100, 0, 100, 0
    test64_rrr remul, r0, r1, r2, 100, 0, F_ZNCV, 0, F_ZNCV
    test64_rrr remul.f, r0, r1, r2, 100, 0, 0, 0, F_V
    test64_rrr remul.f, r0, r1, r2, 100, 0, F_Z | F_N | F_C, 0, F_C | F_V
    test64_rri remul.f, r0, r1, 0, ALL1, F_Z, 0, F_V
    test64_rri remul.eq.f, r1, r1, 0, 100, F_Z, 0, F_V
    test64_rri remul.ne.f, r1, r1, 0, 100, F_Z, 100, F_Z

    test_end
