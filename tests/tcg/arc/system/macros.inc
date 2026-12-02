/*
 * Macros for ARC instruction tests in assembly
 *
 * A test defines main, which crt0 calls, and uses test_begin and
 * test_end around its checks. main exits with 0 if all checks pass,
 * or with 1 at the first failure. At that point blink holds the
 * address right after the failed check.
 *
 * Each check:
 *
 *   1. Loads POISON into the destination register, then the source
 *      values into the source registers. If registers repeat, the
 *      last load wins: d first, then b, then c.
 *   2. Sets Z, N, C and V to "fin" with FLAG, keeping the other
 *      STATUS32 bits.
 *   3. Runs the instruction.
 *   4. Compares ZNCV with "fout" and the destination with "res".
 *
 * Instructions that do not run because of a false condition leave
 * the destination unchanged. So their result is POISON, or the source
 * value when the destination is also a source.
 *
 * Any register may be an operand, including sp and gp, except these:
 *   r22 - scratch register
 *   r23 - saved sp
 *   r24 - saved gp
 *   blink - the return address for fail
 */

#define F_V    0x100
#define F_C    0x200
#define F_N    0x400
#define F_Z    0x800
#define F_ZNCV 0xf00
#define F_ZNV  0xd00

#define POISON 0xdeadbeef

#ifdef __ARC64_ARCH64__
#define MOVP     movl
#define ADD_S_SP addl_s
#define SUB_S_SP subl_s
#else
#define MOVP     mov
#define ADD_S_SP add_s
#define SUB_S_SP sub_s
#endif

.macro test_begin
    .text
    .global main
main:
    MOVP    r23, sp
    MOVP    r24, gp
.endm

.macro test_end
    mov     r0, 0
    b       1f
    /* bl.ne needs a 32-bit aligned target */
    .align  4
fail:
    mov     r0, 1
1:
    MOVP    sp, r23
    MOVP    gp, r24
    j       _exit
.endm

/* Set ZNCV to \flags, keep the other STATUS32 bits */
.macro set_flags flags
    lr      r22, [status32]
    bic     r22, r22, F_ZNCV
    or      r22, r22, \flags
    flag    r22
.endm

/* Fail if ZNCV is not \flags. It must run before any other check. */
.macro check_flags flags
    lr      r22, [status32]
    and     r22, r22, F_ZNCV
    cmp     r22, \flags
    bl.ne   fail
.endm

/* Fail if \reg is not \val */
.macro check reg, val
    cmp     \reg, \val
    bl.ne   fail
.endm

/* insn d, b, c: b and c are registers */
.macro test_rrr insn, d, b, c, bval, cval, fin, res, fout
    mov     \d, POISON
    mov     \b, \bval
    mov     \c, \cval
    set_flags \fin
    \insn   \d, \b, \c
    check_flags \fout
    check   \d, \res
.endm

/* insn d, b, imm: imm is an immediate (u6, s12, LIMM, ...) */
.macro test_rri insn, d, b, imm, bval, fin, res, fout
    mov     \d, POISON
    mov     \b, \bval
    set_flags \fin
    \insn   \d, \b, \imm
    check_flags \fout
    check   \d, \res
.endm

/* insn d, imm, c: imm is a LIMM in the b operand */
.macro test_rir insn, d, imm, c, cval, fin, res, fout
    mov     \d, POISON
    mov     \c, \cval
    set_flags \fin
    \insn   \d, \imm, \c
    check_flags \fout
    check   \d, \res
.endm

/* insn d, c: a single source register */
.macro test_rr insn, d, c, cval, fin, res, fout
    mov     \d, POISON
    mov     \c, \cval
    set_flags \fin
    \insn   \d, \c
    check_flags \fout
    check   \d, \res
.endm

/* insn d, imm: a single immediate source */
.macro test_ri insn, d, imm, fin, res, fout
    mov     \d, POISON
    set_flags \fin
    \insn   \d, \imm
    check_flags \fout
    check   \d, \res
.endm

/*
 * Instructions without a destination, such as CMP and TST. The checks
 * also verify that the sources are not changed.
 */

/* insn b, c */
.macro test_cmp_rr insn, b, c, bval, cval, fin, fout
    mov     \b, \bval
    mov     \c, \cval
    set_flags \fin
    \insn   \b, \c
    check_flags \fout
    check   \b, \bval
    check   \c, \cval
.endm

/* insn b, imm */
.macro test_cmp_ri insn, b, imm, bval, fin, fout
    mov     \b, \bval
    set_flags \fin
    \insn   \b, \imm
    check_flags \fout
    check   \b, \bval
.endm

/* insn imm, c: imm is a LIMM in the b operand */
.macro test_cmp_ir insn, imm, c, cval, fin, fout
    mov     \c, \cval
    set_flags \fin
    \insn   \imm, \c
    check_flags \fout
    check   \c, \cval
.endm
