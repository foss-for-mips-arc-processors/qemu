/*
 * Macros for the tests of exceptions in assembly. They use exc_lib.c: the
 * handler saves the exception, clears STATUS32.DE and returns to the code after
 * the check. A test calls "bl exc_init" first and may check several
 * cases one after another. r0 and r22 are scratch registers, r1 and
 * the others are free for the test.
 *
 * GAS rejects a jump, a branch or an instruction with LIMM in a delay slot,
 * and a jump or a branch with a delay slot and LIMM, so such an instruction
 * is written as its encoding: .short with its 16-bit halves in the order of
 * memory (the first one is the half with the major opcode, the LIMM goes last,
 * its high half first). A comment next to it shows the assembly.
 */

#include "macros.inc"

#define ECR_ILLEGAL_INSTRUCTION  0x00020000
#define ECR_ILLEGAL_SEQUENCE     0x00020100
#define STATUS32_DE              0x40

/* Forget the exceptions and make the handler return to \resume */
.macro exc_reset resume
    mov     r0, 0
    st      r0, [exc_count]
    mov     r0, \resume
    st      r0, [exc_resume]
.endm

/* Check that there was one exception, with \ecr and \efa (and ERET), STATUS32.DE = \de */
.macro exc_check ecr, efa, de
    ld      r0, [exc_count]
    check   r0, 1
    ld      r0, [exc_ecr]
    check   r0, \ecr
    ld      r0, [exc_efa]
    check   r0, \efa
    ld      r0, [exc_eret]
    check   r0, \efa
    ld      r0, [exc_erstatus]
    and     r0, r0, STATUS32_DE
    check   r0, \de
.endm

/* Check that there was no exception */
.macro exc_check_none
    ld      r0, [exc_count]
    check   r0, 0
.endm

/*
 * A taken branch \branch with a delay slot, and the delay slot instruction as
 * 1 to 4 halves of its encoding. The branch targets "9f", or r1, blink
 * (jumps) or r3 = 5 (dbnz), and they all go to "9:", which fails: the
 * exception must be raised in the delay slot, with STATUS32.DE.
 * Z is 1 for the conditions.
 */
.macro delay_slot_raises branch, hw0, hw1, hw2, hw3
    exc_reset 2f
    mov     r1, 2f
    mov     blink, 2f
    mov     r3, 5
    cmp     r0, r0
    .align  4
    \branch
slot\@:
    .short  \hw0
    .ifnb \hw1
    .short  \hw1
    .endif
    .ifnb \hw2
    .short  \hw2
    .endif
    .ifnb \hw3
    .short  \hw3
    .endif
    /* GAS does not know that the encoding above is a delay slot */
    nop
9:
    b       fail
2:
    exc_check ECR_ILLEGAL_SEQUENCE, slot\@, STATUS32_DE
.endm

/*
 * A jump or a branch with a delay slot and LIMM, as 4 halves of its encoding.
 * Z is \z for the condition. It must raise Illegal Instruction at the branch,
 * STATUS32.DE is not set. If it does not, it falls to the code that fails.
 */
.macro branch_limm_raises z, hw0, hw1, hw2, hw3
    exc_reset 2f
    .if \z
    cmp     r0, r0
    .else
    cmp     r0, 1
    .endif
    .align  4
branch\@:
    .short  \hw0, \hw1, \hw2, \hw3
    nop
    b       fail
2:
    exc_check ECR_ILLEGAL_INSTRUCTION, branch\@, 0
.endm
