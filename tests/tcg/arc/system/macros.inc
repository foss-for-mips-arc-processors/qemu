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

/*
 * Branches and jumps
 *
 * A check runs a branch (or a jump) that goes over a "skipped" marker to a
 * "taken" marker. r0 is the marker, so tests must not use r0 as an operand.
 * The check verifies the result, that the flags did not change, and for
 * the branches with a link (BL, JL, JLI) the value of blink: the address
 * after the branch or its delay slot if the branch is taken, and an
 * unchanged blink if it is not taken. Every check also verifies the
 * delay slot. If "align" is set, the branch is 4-byte aligned, for
 * 16-bit BL_S and JL_S.
 */

#define TAKEN        0xdead
#define SKIPPED      0xbeef
#define BLINK_POISON 0x12345678

.macro _br_run pre, insn, label, exp, fin, slot, link, align
    .if \link
    mov     blink, BLINK_POISON
    .endif
    \pre
    .if \align
    .p2align 2
    .endif
    \insn
    \slot
.Lr\@:
    mov     r0, SKIPPED
    b       .Ld\@
    .p2align 2
\label:
    mov     r0, TAKEN
.Ld\@:
    .ifnb \fin
    check_flags \fin
    .endif
    .if \link
    .if \exp == TAKEN
    check   blink, .Lr\@
    .else
    check   blink, BLINK_POISON
    .endif
    .endif
    check   r0, \exp
.endm

/* insn target: B, BL, DBNZ and so on. The target is added to insn. */
.macro test_br insn, exp, fin=F_ZNCV, slot=, link=0, align=0
    _br_run "set_flags \fin", "\insn .Lt\@", .Lt\@, \exp, \fin, "\slot", \link, \align
.endm

/* insn @target: J and JL with a LIMM target */
.macro test_ja insn, exp, fin=F_ZNCV, slot=, link=0, align=0
    _br_run "set_flags \fin", "\insn @.Lt\@", .Lt\@, \exp, \fin, "\slot", \link, \align
.endm

/* insn [reg]: J and JL, the target is loaded into reg */
.macro test_jr insn, reg, exp, fin=F_ZNCV, slot=, link=0, align=0
    mov     \reg, .Lt\@
    _br_run "set_flags \fin", "\insn [\reg]", .Lt\@, \exp, \fin, "\slot", \link, \align
.endm

/* insn b, c, target: BRcc and BBITn with two registers */
.macro test_br_rr insn, b, c, bval, cval, exp, fin=F_ZNCV, slot=
    mov     \b, \bval
    mov     \c, \cval
    test_br "\insn \b, \c,", \exp, \fin, "\slot"
    check   \b, \bval
    check   \c, \cval
.endm

/* insn b, imm, target: imm is u6 or a LIMM */
.macro test_br_ri insn, b, imm, bval, exp, fin=F_ZNCV, slot=
    mov     \b, \bval
    test_br "\insn \b, \imm,", \exp, \fin, "\slot"
    check   \b, \bval
.endm

/* insn imm, c, target: imm is a LIMM in the b operand */
.macro test_br_ir insn, imm, c, cval, exp, fin=F_ZNCV, slot=
    mov     \c, \cval
    test_br "\insn \imm, \c,", \exp, \fin, "\slot"
    check   \c, \cval
.endm

/* insn target after "sub.f r3, b, c", the flags are from the subtraction */
.macro test_sub_br insn, bval, cval, exp
    mov     r1, \bval
    mov     r2, \cval
    _br_run "sub.f r3, r1, r2", "\insn .Lt\@", .Lt\@, \exp, , , 0, 0
.endm

/*
 * Branches and jumps with every condition code. "cond" is true if the
 * branch is taken, it is an expression of the flags cZ, cN, cC and cV. It
 * is checked with all 16 combinations of the flags. The mnemonic is prefix,
 * cc and suffix: "b." "eq" "" is b.eq and "b" "eq" "_s" is beq_s. If reg is
 * set, it is a jump, for example "j." "eq" "" and r13 is j.eq [r13].
 */
.macro test_cc_all prefix, cc, suffix, cond, slot=, link=0, align=0, reg=
    .set _f, 0
    .rept 16
    .set cZ, (_f >> 3) & 1
    .set cN, (_f >> 2) & 1
    .set cC, (_f >> 1) & 1
    .set cV, _f & 1
    .if \cond
    _test_cc_one \prefix\cc\suffix, TAKEN, (_f << 8), "\slot", \link, \align, \reg
    .else
    _test_cc_one \prefix\cc\suffix, SKIPPED, (_f << 8), "\slot", \link, \align, \reg
    .endif
    .set _f, _f + 1
    .endr
.endm

.macro _test_cc_one insn, exp, fin, slot, link, align, reg
    .ifb \reg
    test_br \insn, \exp, \fin, "\slot", \link, \align
    .else
    test_jr \insn, \reg, \exp, \fin, "\slot", \link, \align
    .endif
.endm

/* Run test_cc_all for all the condition codes */
.macro test_all_cc macro, prefix, suffix, slot=, link=0, reg=
    \macro \prefix, eq, \suffix, "cZ == 1", "\slot", \link, reg=\reg
    \macro \prefix, ne, \suffix, "cZ == 0", "\slot", \link, reg=\reg
    \macro \prefix, pl, \suffix, "cN == 0", "\slot", \link, reg=\reg
    \macro \prefix, mi, \suffix, "cN == 1", "\slot", \link, reg=\reg
    \macro \prefix, cs, \suffix, "cC == 1", "\slot", \link, reg=\reg
    \macro \prefix, cc, \suffix, "cC == 0", "\slot", \link, reg=\reg
    \macro \prefix, vs, \suffix, "cV == 1", "\slot", \link, reg=\reg
    \macro \prefix, vc, \suffix, "cV == 0", "\slot", \link, reg=\reg
    \macro \prefix, gt, \suffix, "(cZ == 0) && (cN == cV)", "\slot", \link, reg=\reg
    \macro \prefix, ge, \suffix, "cN == cV", "\slot", \link, reg=\reg
    \macro \prefix, lt, \suffix, "cN != cV", "\slot", \link, reg=\reg
    \macro \prefix, le, \suffix, "(cZ == 1) || (cN != cV)", "\slot", \link, reg=\reg
    \macro \prefix, hi, \suffix, "(cC == 0) && (cZ == 0)", "\slot", \link, reg=\reg
    \macro \prefix, ls, \suffix, "(cC == 1) || (cZ == 1)", "\slot", \link, reg=\reg
    \macro \prefix, pnz, \suffix, "(cZ == 0) && (cN == 0)", "\slot", \link, reg=\reg
.endm

/*
 * BI idx: the entry i of a table after the instruction is
 * "mov_s r0, 0xa0 + i; b_s done", 4 bytes. pre sets the index, exp is
 * the value of r0 if the right entry is selected.
 */
.macro test_bi pre, idx, n, exp
    mov     r0, POISON
    \pre
    bi      \idx
    .set _i, 0
    .rept \n
    mov_s   r0, (0xa0 + _i)
    b_s     .Ld\@
    .set _i, _i + 1
    .endr
.Ld\@:
    check   r0, \exp
.endm

/*
 * BIH idx: the entry i of the table is "b_s pad_i", 2 bytes. The pads
 * after the table are "mov_s r0, 0xa0 + i; b_s done".
 */
.macro test_bih pre, idx, n, exp
    mov     r0, POISON
    \pre
    bih     \idx
    .irp i, 0, 1, 2, 3, 4, 5, 6, 7
    .if \i < \n
    b_s     .Lp\@_\i
    .endif
    .endr
    .irp i, 0, 1, 2, 3, 4, 5, 6, 7
    .if \i < \n
.Lp\@_\i:
    mov_s   r0, (0xa0 + \i)
    b_s     .Ld\@
    .endif
    .endr
.Ld\@:
    check   r0, \exp
.endm

/* JLI_BASE */
.macro set_jli_base val
    mov     r22, \val
    sr      r22, [jli_base]
.endm

/* jli_s idx: r0 is the result of the handler of the table */
.macro test_jli idx, exp
    mov     r0, POISON
    jli_s   \idx
    check   r0, \exp
.endm

/*
 * Loads and stores
 *
 * The tests use two 256-byte buffers, 8-byte aligned. define_bufs creates
 * them after test_end:
 *
 *   read_buf   byte i is (i + 1) & 0xff for i < 252, so the word at 0 is
 *              0x04030201, and the last 4 bytes are 0x00 0x80 0xfe 0xca
 *   write_buf  zero, clear_write_buf zeroes it again
 *
 * The check macros set the base register and the data register, run the
 * instruction with all the flags set and check the flags are not changed,
 * the data register and the final value of the base register: it is
 * unchanged unless the instruction updates it (.a, .ab) and the test gives
 * the expected value in "bexp", an offset from the start of the buffer.
 * The data of a store is checked in the memory with check_mem. r20 and r21
 * are used as scratch registers.
 */

.macro define_bufs
    .data
    .p2align 3
read_buf:
    .set _i, 0
    .rept 252
    .byte (_i + 1) & 0xff
    .set _i, _i + 1
    .endr
    .byte 0x00, 0x80, 0xfe, 0xca
    .bss
    .p2align 3
write_buf:
    .space 256
    .text
.endm

.macro clear_write_buf
    mov     r21, write_buf
    mov     r20, 64
.Lcl\@:
    st.ab   0, [r21, 4]
    dbnz    r20, .Lcl\@
.endm

/* insn d, [b, off]: b is read_buf + boff */
.macro test_ld insn, d, b, off, boff, exp, bexp=
    mov     \d, POISON
    mov     \b, read_buf + \boff
    set_flags F_ZNCV
    \insn   \d, [\b, \off]
    check_flags F_ZNCV
    check   \d, \exp
    .ifb \bexp
    check   \b, read_buf + \boff
    .else
    check   \b, read_buf + \bexp
    .endif
.endm

/* insn d, [b, c]: b is read_buf + boff, c is cval */
.macro test_ld_rr insn, d, b, c, boff, cval, exp, bexp=
    mov     \d, POISON
    mov     \b, read_buf + \boff
    mov     \c, \cval
    set_flags F_ZNCV
    \insn   \d, [\b, \c]
    check_flags F_ZNCV
    check   \d, \exp
    check   \c, \cval
    .ifb \bexp
    check   \b, read_buf + \boff
    .else
    check   \b, read_buf + \bexp
    .endif
.endm

/* insn src, [b, off]: b is write_buf + boff, src is val */
.macro test_st insn, src, b, off, boff, val, bexp=
    mov     \src, \val
    mov     \b, write_buf + \boff
    set_flags F_ZNCV
    \insn   \src, [\b, \off]
    check_flags F_ZNCV
    check   \src, \val
    .ifb \bexp
    check   \b, write_buf + \boff
    .else
    check   \b, write_buf + \bexp
    .endif
.endm

/* insn src, [b, c]: b is write_buf + boff, c is cval */
.macro test_st_rr insn, src, b, c, boff, cval, val, bexp=
    mov     \src, \val
    mov     \b, write_buf + \boff
    mov     \c, \cval
    set_flags F_ZNCV
    \insn   \src, [\b, \c]
    check_flags F_ZNCV
    check   \src, \val
    check   \c, \cval
    .ifb \bexp
    check   \b, write_buf + \boff
    .else
    check   \b, write_buf + \bexp
    .endif
.endm

/* insn imm, [b, off]: a store of a w6 constant */
.macro test_st_i insn, imm, b, off, boff, bexp=
    mov     \b, write_buf + \boff
    set_flags F_ZNCV
    \insn   \imm, [\b, \off]
    check_flags F_ZNCV
    .ifb \bexp
    check   \b, write_buf + \boff
    .else
    check   \b, write_buf + \bexp
    .endif
.endm

/* Check the memory of write_buf: insn is ld, ldb, ldh, ldh.x... */
.macro check_mem insn, off, exp
    mov     r21, write_buf + \off
    \insn   r21, [r21]
    check   r21, \exp
.endm

/* The load and the store instructions of the width of a register */
#ifdef __ARC64_ARCH64__
#define LDW  ldl
#define STW  stl
#else
#define LDW  ld
#define STW  st
#endif
