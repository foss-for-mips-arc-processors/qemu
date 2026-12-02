/*
 * LDI and LDI_S: load a word from the table at ldi_base
 *
 * ldi b, [c] loads from ldi_base + (c << 2)
 */

#include "macros.inc"

#define AUX_LDI_BASE 0x291

.macro set_ldi_base val
    mov     r22, \val
    sr      r22, [AUX_LDI_BASE]
.endm

/* ldi d, [idx]: idx is u6, s12 or a LIMM */
.macro test_ldi insn, d, idx, exp
    mov     \d, POISON
    set_flags F_ZNCV
    \insn   \d, [\idx]
    check_flags F_ZNCV
    check   \d, \exp
.endm

/* ldi d, [c]: c is set to cval */
.macro test_ldi_r insn, d, c, cval, exp
    mov     \d, POISON
    mov     \c, \cval
    set_flags F_ZNCV
    \insn   \d, [\c]
    check_flags F_ZNCV
    check   \d, \exp
    check   \c, \cval
.endm

    test_begin

#ifdef __ARCHS__
    /* ldi b, [c] */
    set_ldi_base ldi_table
    test_ldi_r ldi, r3, r2, 0, 0xcafe0000
    test_ldi_r ldi, r3, r2, 1, 0xcafe0001
    test_ldi_r ldi, r3, r2, 5, 0xcafe0005
    test_ldi_r ldi, r3, r2, 63, 0xcafe003f
    test_ldi_r ldi, r10, r2, 7, 0xcafe0007
    test_ldi_r ldi, r2, r4, 12, 0xcafe000c
    /* b and c are the same register */
    mov     r2, 9
    ldi     r2, [r2]
    check   r2, 0xcafe0009

    /* ldi b, [u6] */
    test_ldi ldi, r4, 0, 0xcafe0000
    test_ldi ldi, r4, 1, 0xcafe0001
    test_ldi ldi, r4, 32, 0xcafe0020
    test_ldi ldi, r4, 63, 0xcafe003f
    test_ldi ldi, r17, 4, 0xcafe0004

    /* ldi b, [s12] with a negative index */
    set_ldi_base ldi_table + 4 * 32
    test_ldi ldi, r5, 0, 0xcafe0020
    test_ldi ldi, r5, -1, 0xcafe001f
    test_ldi ldi, r5, -2, 0xcafe001e
    test_ldi ldi, r5, -32, 0xcafe0000
    test_ldi ldi, r5, 31, 0xcafe003f
    /* ldi b, [s12] with an index above u6 */
    set_ldi_base ldi_table - 4 * 64
    test_ldi ldi, r5, 64, 0xcafe0000
    test_ldi ldi, r5, 127, 0xcafe003f
    set_ldi_base ldi_table - 4 * (2047 - 10)
    test_ldi ldi, r5, 2047, 0xcafe000a
    set_ldi_base ldi_table + 4 * 2048
    test_ldi ldi, r5, -2048, 0xcafe0000

    /* ldi b, [LIMM] */
    set_ldi_base ldi_table - 4 * 0x800
    test_ldi ldi, r6, 0x800, 0xcafe0000
    test_ldi ldi, r7, 0x801, 0xcafe0001
    test_ldi ldi, r19, 0x802, 0xcafe0002

    /* ldi 0, [idx]: the value is discarded */
    set_ldi_base ldi_table
    mov     r2, 5
    mov     r8, 0xdeadbeef
    mov     r9, 0xcafebabe
    set_flags F_ZNCV
    ldi     0, [r2]
    check_flags F_ZNCV
    check   r2, 5
    check   r8, 0xdeadbeef
    check   r9, 0xcafebabe
    mov     r8, 0xfeedface
    ldi     0, [3]
    check   r8, 0xfeedface
    set_ldi_base ldi_table + 4 * 32
    mov     r8, 0xa5a5a5a5
    ldi     0, [-1]
    check   r8, 0xa5a5a5a5
    /* The base is not changed */
    set_ldi_base ldi_table
    ldi     0, [3]
    lr      r1, [AUX_LDI_BASE]
    check   r1, ldi_table

    /* ldi_s b, [u7]: the registers are r0-r3 and r12-r15 */
    set_ldi_base ldi_table
    test_ldi ldi_s, r0, 0, 0xcafe0000
    test_ldi ldi_s, r1, 1, 0xcafe0001
    test_ldi ldi_s, r3, 4, 0xcafe0004
    test_ldi ldi_s, r12, 9, 0xcafe0009
    test_ldi ldi_s, r15, 32, 0xcafe0020
    test_ldi ldi_s, r0, 63, 0xcafe003f
    test_ldi ldi_s, r1, 8, 0xcafe0008
    test_ldi ldi_s, r2, 11, 0xcafe000b
    set_ldi_base ldi_table - 4 * 64
    test_ldi ldi_s, r13, 127, 0xcafe003f
    test_ldi ldi_s, r13, 64, 0xcafe0000

    /* The base can be changed */
    set_ldi_base ldi_table
    test_ldi ldi_s, r0, 10, 0xcafe000a
    set_ldi_base ldi_table + 4
    test_ldi ldi_s, r0, 10, 0xcafe000b
    set_ldi_base ldi_table + 4 * 20
    test_ldi ldi_s, r0, 3, 0xcafe0017
    set_ldi_base ldi_table + 4 * 40
    test_ldi ldi, r5, -5, 0xcafe0023
#endif

    test_end

#ifdef __ARCHS__
    .data
    .p2align 2
ldi_table:
    .set _i, 0
    .rept 64
    .word 0xcafe0000 + _i
    .set _i, _i + 1
    .endr
    .text
#endif
