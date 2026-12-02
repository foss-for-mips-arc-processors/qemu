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

/*
 * Loads and stores with 64-bit data, the same as test_ld and test_st in
 * macros.inc, and the same buffers. The data registers are checked as
 * 64-bit values, and so are the base registers. The offset registers are
 * loaded with li64, so a negative offset is a 64-bit value.
 */

/* Fail if the 64-bit \reg is not the address \addr, a 32-bit address */
.macro checkl_addr reg, addr
    movl    r22, \addr
    cmpl    \reg, r22
    bl.ne   fail
.endm

/* insn d, [b, off]: b is read_buf + boff */
.macro testl_ld insn, d, b, off, boff, exp, bexp=
    li64    \d, POISON64
    movl    \b, read_buf + \boff
    set_flags F_ZNCV
    \insn   \d, [\b, \off]
    check_flags F_ZNCV
    checkl  \d, \exp
    .ifb \bexp
    checkl_addr \b, read_buf + \boff
    .else
    checkl_addr \b, read_buf + \bexp
    .endif
.endm

/* insn d, [b, c]: b is read_buf + boff, c is cval */
.macro testl_ld_rr insn, d, b, c, boff, cval, exp, bexp=
    li64    \d, POISON64
    movl    \b, read_buf + \boff
    li64    \c, \cval
    set_flags F_ZNCV
    \insn   \d, [\b, \c]
    check_flags F_ZNCV
    checkl  \d, \exp
    checkl  \c, \cval
    .ifb \bexp
    checkl_addr \b, read_buf + \boff
    .else
    checkl_addr \b, read_buf + \bexp
    .endif
.endm

/* insn src, [b, off]: b is write_buf + boff, src is val */
.macro testl_st insn, src, b, off, boff, val, bexp=
    li64    \src, \val
    movl    \b, write_buf + \boff
    set_flags F_ZNCV
    \insn   \src, [\b, \off]
    check_flags F_ZNCV
    checkl  \src, \val
    .ifb \bexp
    checkl_addr \b, write_buf + \boff
    .else
    checkl_addr \b, write_buf + \bexp
    .endif
.endm

/* insn imm, [b, off]: a store of a w6 constant or a LIMM */
.macro testl_st_i insn, imm, b, off, boff, bexp=
    movl    \b, write_buf + \boff
    set_flags F_ZNCV
    \insn   \imm, [\b, \off]
    check_flags F_ZNCV
    .ifb \bexp
    checkl_addr \b, write_buf + \boff
    .else
    checkl_addr \b, write_buf + \bexp
    .endif
.endm

/* Check the memory of write_buf: insn is ldl, ld, ldb, ldh... */
.macro checkl_mem insn, off, exp
    movl    r21, write_buf + \off
    \insn   r21, [r21]
    checkl  r21, \exp
.endm

/*
 * Loads and stores of a pair of registers, LDDL and STDL. d is the first
 * register of the pair and d1 is the second one. The data is the low and
 * the high 64-bit values.
 */

/* insn d:d1, [b, off]: b is read_buf + boff */
.macro testl_ldd insn, d, d1, b, off, boff, lo, hi, bexp=
    li64    \d, POISON64
    li64    \d1, POISON64
    movl    \b, read_buf + \boff
    set_flags F_ZNCV
    \insn   \d, [\b, \off]
    check_flags F_ZNCV
    checkl  \d, \lo
    checkl  \d1, \hi
    .ifb \bexp
    checkl_addr \b, read_buf + \boff
    .else
    checkl_addr \b, read_buf + \bexp
    .endif
.endm

/* insn d:d1, [b, c]: b is read_buf + boff, c is cval */
.macro testl_ldd_rr insn, d, d1, b, c, boff, cval, lo, hi, bexp=
    li64    \d, POISON64
    li64    \d1, POISON64
    movl    \b, read_buf + \boff
    li64    \c, \cval
    set_flags F_ZNCV
    \insn   \d, [\b, \c]
    check_flags F_ZNCV
    checkl  \d, \lo
    checkl  \d1, \hi
    checkl  \c, \cval
    .ifb \bexp
    checkl_addr \b, read_buf + \boff
    .else
    checkl_addr \b, read_buf + \bexp
    .endif
.endm

/* insn s:s1, [b, off]: b is write_buf + boff */
.macro testl_std insn, s, s1, b, off, boff, lo, hi, bexp=
    li64    \s, \lo
    li64    \s1, \hi
    movl    \b, write_buf + \boff
    set_flags F_ZNCV
    \insn   \s, [\b, \off]
    check_flags F_ZNCV
    checkl  \s, \lo
    checkl  \s1, \hi
    .ifb \bexp
    checkl_addr \b, write_buf + \boff
    .else
    checkl_addr \b, write_buf + \bexp
    .endif
.endm

/* Run one instruction with all the flags set, the flags are not changed */
.macro test_nf insn:vararg
    set_flags F_ZNCV
    \insn
    check_flags F_ZNCV
.endm
