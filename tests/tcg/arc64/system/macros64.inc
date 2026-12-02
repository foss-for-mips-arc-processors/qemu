/*
 * Macros for ARC64 (HS6x) instruction tests with 64-bit operands
 *
 * These are the 64-bit versions of the macros in macros.inc, with the
 * same arguments and the same conventions. All values are 64-bit and
 * the result is compared as a 64-bit value. Register r22 is also used
 * as the scratch register for 64-bit constants.
 */

#include "macros.inc"

#define POISON64 0xdeadbeefcafef00d

/* Load a 64-bit constant. The lower half is a zero-extended LIMM. */
.macro li64 reg, val
    movhl   \reg, (((\val) >> 32) & 0xffffffff)
    orl     \reg, \reg, ((\val) & 0xffffffff)
.endm

/* Fail if the 64-bit \reg is not \val */
.macro checkl reg, val
    li64    r22, \val
    cmpl    \reg, r22
    bl.ne   fail
.endm

/* insn d, b, c: b and c are registers */
.macro testl_rrr insn, d, b, c, bval, cval, fin, res, fout
    li64    \d, POISON64
    li64    \b, \bval
    li64    \c, \cval
    set_flags \fin
    \insn   \d, \b, \c
    check_flags \fout
    checkl  \d, \res
.endm

/* insn d, b, imm: imm is an immediate (u6, s12, LIMM, ...) */
.macro testl_rri insn, d, b, imm, bval, fin, res, fout
    li64    \d, POISON64
    li64    \b, \bval
    set_flags \fin
    \insn   \d, \b, \imm
    check_flags \fout
    checkl  \d, \res
.endm

/* insn d, imm, c: imm is a LIMM in the b operand */
.macro testl_rir insn, d, imm, c, cval, fin, res, fout
    li64    \d, POISON64
    li64    \c, \cval
    set_flags \fin
    \insn   \d, \imm, \c
    check_flags \fout
    checkl  \d, \res
.endm

/* insn d, c: a single source register */
.macro testl_rr insn, d, c, cval, fin, res, fout
    li64    \d, POISON64
    li64    \c, \cval
    set_flags \fin
    \insn   \d, \c
    check_flags \fout
    checkl  \d, \res
.endm

/* insn d, imm: a single immediate source */
.macro testl_ri insn, d, imm, fin, res, fout
    li64    \d, POISON64
    set_flags \fin
    \insn   \d, \imm
    check_flags \fout
    checkl  \d, \res
.endm

/*
 * Instructions without a destination, such as CMPL and TSTL. The checks
 * also verify that the sources are not changed.
 */

/* insn b, c */
.macro testl_cmp_rr insn, b, c, bval, cval, fin, fout
    li64    \b, \bval
    li64    \c, \cval
    set_flags \fin
    \insn   \b, \c
    check_flags \fout
    checkl  \b, \bval
    checkl  \c, \cval
.endm

/* insn b, imm */
.macro testl_cmp_ri insn, b, imm, bval, fin, fout
    li64    \b, \bval
    set_flags \fin
    \insn   \b, \imm
    check_flags \fout
    checkl  \b, \bval
.endm

/* insn imm, c: imm is a LIMM in the b operand */
.macro testl_cmp_ir insn, imm, c, cval, fin, fout
    li64    \c, \cval
    set_flags \fin
    \insn   \imm, \c
    check_flags \fout
    checkl  \c, \cval
.endm

/*
 * Branches with 64-bit operands
 */

/* insn b, c, target: BRccL and BBITnL with two registers */
.macro testl_br_rr insn, b, c, bval, cval, exp, fin=F_ZNCV, slot=
    li64    \b, \bval
    li64    \c, \cval
    test_br "\insn \b, \c,", \exp, \fin, "\slot"
    checkl  \b, \bval
    checkl  \c, \cval
.endm

/* insn b, imm, target: imm is u6 or a LIMM */
.macro testl_br_ri insn, b, imm, bval, exp, fin=F_ZNCV, slot=
    li64    \b, \bval
    test_br "\insn \b, \imm,", \exp, \fin, "\slot"
    checkl  \b, \bval
.endm
