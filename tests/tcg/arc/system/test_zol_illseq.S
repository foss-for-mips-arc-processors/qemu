/*
 * Zero overhead loop: a jump or a branch (taken or not, with or without a delay
 * slot), a loop, ENTER_S, LEAVE_S, JLI_S, BI or DBNZ as the last instruction of
 * a loop, and the delay slot of a taken branch there, raise Illegal Instruction
 * Sequence before the instruction runs, as nSIM for HS does. ERET and EFA are the address of the instruction,
 * STATUS32.DE is set for a delay slot, and LP_COUNT is not changed.
 *
 * GAS rejects such a loop at the label of its end, so the end is set with
 * "end_x = ." which the check of GAS does not see. Each case falls to "9:",
 * which fails, if there is no exception. GAS for EM does not know BI, JLI_S,
 * ENTER_S and LEAVE_S, so they are written as their encodings.
 */

#include "macros_exc.inc"

/* Start a case: a loop of 3 iterations follows */
.macro zol_begin
    exc_reset 2f
    mov     lp_count, 3
    .align  4
.endm

/* End a case: one exception at \efa, STATUS32.DE = \de */
.macro zol_end efa, de
9:
    b       fail
2:
    exc_check ECR_ILLEGAL_SEQUENCE, \efa, \de
    check   lp_count, 3
.endm

    test_begin

    bl      exc_init

    /* B, taken */
    zol_begin
    lp      end_b
    add     r2, r2, 1
efa_b:
    b       9f
end_b = .
    zol_end efa_b, 0

    /* BNE, not taken */
    zol_begin
    lp      end_bne
    cmp     r2, r2
efa_bne:
    bne     9f
end_bne = .
    zol_end efa_bne, 0

    /* B_S */
    zol_begin
    lp      end_b_s
    add     r2, r2, 1
efa_b_s:
    b_s     9f
end_b_s = .
    zol_end efa_b_s, 0

    /* BL */
    zol_begin
    lp      end_bl
    add     r2, r2, 1
efa_bl:
    bl      9f
end_bl = .
    zol_end efa_bl, 0

    /* B.D: its delay slot is after the loop */
    zol_begin
    lp      end_b_d
    add     r2, r2, 1
efa_b_d:
    b.d     9f
end_b_d = .
    nop
    zol_end efa_b_d, 0

    /* BNE.D, not taken: its delay slot is after the loop */
    zol_begin
    lp      end_bne_d
    cmp     r2, r2
efa_bne_d:
    bne.d   9f
end_bne_d = .
    nop
    zol_end efa_bne_d, 0

    /* JNE.D [r4], not taken */
    zol_begin
    mov     r4, 9f
    lp      end_jne_d
    cmp     r2, r2
efa_jne_d:
    jne.d   [r4]
end_jne_d = .
    nop
    zol_end efa_jne_d, 0

    /* BRNE.D, not taken */
    zol_begin
    lp      end_brne_d
    add     r2, r2, 1
efa_brne_d:
    brne.d  r2, r2, 9f
end_brne_d = .
    nop
    zol_end efa_brne_d, 0

    /* The delay slot of a taken B.D */
    zol_begin
    lp      end_ds
    b.d     9f
efa_ds:
    add     r3, r3, 1
end_ds = .
    zol_end efa_ds, STATUS32_DE

    /* J [r4] */
    zol_begin
    mov     r4, 9f
    lp      end_j
    add     r2, r2, 1
efa_j:
    j       [r4]
end_j = .
    zol_end efa_j, 0

    /* J_S [blink] */
    zol_begin
    mov     blink, 9f
    lp      end_j_s
    add     r2, r2, 1
efa_j_s:
    j_s     [blink]
end_j_s = .
    zol_end efa_j_s, 0

    /* BREQ, taken */
    zol_begin
    lp      end_breq
    add     r2, r2, 1
efa_breq:
    breq    r2, r2, 9f
end_breq = .
    zol_end efa_breq, 0

    /* BBIT0 */
    zol_begin
    lp      end_bbit0
    add     r2, r2, 1
efa_bbit0:
    bbit0   r2, 31, 9f
end_bbit0 = .
    zol_end efa_bbit0, 0

    /* DBNZ */
    zol_begin
    lp      end_dbnz
    add     r2, r2, 1
efa_dbnz:
    dbnz    r3, 9f
end_dbnz = .
    zol_end efa_dbnz, 0

    /* BI [r1] */
    zol_begin
    mov     r1, 0
    lp      end_bi
    add     r2, r2, 1
efa_bi:
    /* bi [r1] */
    .short  0x2024, 0x0040
end_bi = .
    zol_end efa_bi, 0

    /* JLI_S */
    zol_begin
    lp      end_jli
    add     r2, r2, 1
efa_jli:
    /* jli_s 0 */
    .short  0x5800
end_jli = .
    zol_end efa_jli, 0

    /* LP */
    zol_begin
    lp      end_lp
    add     r2, r2, 1
efa_lp:
    lp      inner_lp
inner_lp = .
end_lp = .
    zol_end efa_lp, 0

    /* ENTER_S */
    zol_begin
    lp      end_enter
    add     r2, r2, 1
efa_enter:
    /* enter_s {r13} */
    .short  0xc0e2
end_enter = .
    zol_end efa_enter, 0

    /* LEAVE_S */
    zol_begin
    lp      end_leave
    add     r2, r2, 1
efa_leave:
    /* leave_s {r13} */
    .short  0xc0c2
end_leave = .
    zol_end efa_leave, 0

    test_end
