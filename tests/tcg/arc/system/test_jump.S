/*
 * Jumps to an absolute address: J, JL, J_S, JL_S and JLI_S, with and
 * without a delay slot
 */

#include "macros.inc"

    test_begin

    /* j [reg] and j @label */
    test_jr j, r13, TAKEN
    test_jr j, r13, TAKEN, 0
    test_ja j, TAKEN
    test_ja j, TAKEN, 0

    /* j.cc [reg]: all condition codes with all the flags */
    test_all_cc test_cc_all, j., "", reg=r13

    /* j.cc @label */
    test_ja j.eq, TAKEN, F_Z
    test_ja j.eq, SKIPPED, 0
    test_ja j.ne, TAKEN, 0
    test_ja j.ne, SKIPPED, F_Z

    /* jl: blink is the address after the jump */
    test_jr jl, r13, TAKEN, F_ZNCV, , 1
    test_jr jl, r13, TAKEN, 0, , 1
    test_ja jl, TAKEN, F_ZNCV, , 1
    test_ja jl, TAKEN, 0, , 1

    /* jl.cc: blink is not changed if the jump is not taken */
    test_all_cc test_cc_all, jl., "", link=1, reg=r13
    test_ja jl.eq, TAKEN, F_Z, , 1
    test_ja jl.eq, SKIPPED, 0, , 1

    /* j_s [reg], j_s [blink], jeq_s [blink] and jne_s [blink] */
    test_jr j_s, r1, TAKEN
    test_jr j_s, r12, TAKEN
    test_jr j_s, blink, TAKEN
    test_jr j_s, blink, TAKEN, 0
    test_jr jeq_s, blink, TAKEN, F_Z
    test_jr jeq_s, blink, SKIPPED, 0
    test_jr jeq_s, blink, SKIPPED, F_N | F_C | F_V
    test_jr jne_s, blink, TAKEN, 0
    test_jr jne_s, blink, SKIPPED, F_Z
    test_jr jne_s, blink, TAKEN, F_N | F_C | F_V

    /* jl_s [reg] */
    test_jr jl_s, r1, TAKEN, F_ZNCV, , 1, 1
    test_jr jl_s, r12, TAKEN, 0, , 1, 1

    /* j.d: the delay slot is executed, 16-bit and 32-bit */
    mov     r1, 0
    mov     r2, 0xabcd
    test_jr j.d, r13, TAKEN, F_ZNCV, "mov_s r1, r2"
    check   r1, 0xabcd
    mov     r1, 0
    test_jr j.d, r13, TAKEN, F_ZNCV, "add r1, r1, 0x123"
    check   r1, 0x123

    /* j.d [blink] */
    mov     r1, 0
    test_jr j.d, blink, TAKEN, F_ZNCV, "mov_s r1, r2"
    check   r1, 0xabcd

    /* jcc.d: the delay slot is executed if the jump is taken or not */
    mov     r1, 0
    test_jr jeq.d, r13, TAKEN, F_Z, "mov_s r1, r2"
    check   r1, 0xabcd
    mov     r1, 0
    test_jr jeq.d, r13, SKIPPED, 0, "mov_s r1, r2"
    check   r1, 0xabcd
    mov     r1, 0
    test_jr jne.d, r13, TAKEN, 0, "add r1, r1, 0x123"
    check   r1, 0x123
    mov     r1, 0
    test_jr jne.d, r13, SKIPPED, F_Z, "add r1, r1, 0x123"
    check   r1, 0x123

    /* jl.d: blink is the address after the delay slot */
    mov     r1, 0
    test_jr jl.d, r13, TAKEN, F_ZNCV, "mov_s r1, r2", 1
    check   r1, 0xabcd
    mov     r1, 0
    test_jr jl.d, r13, TAKEN, F_ZNCV, "add r1, r1, 0x123", 1
    check   r1, 0x123

    /* jlcc.d: blink is not changed if the jump is not taken */
    mov     r1, 0
    test_jr jleq.d, r13, SKIPPED, 0, "mov_s r1, r2", 1
    check   r1, 0xabcd
    mov     r1, 0
    test_jr jleq.d, r13, TAKEN, F_Z, "mov_s r1, r2", 1
    check   r1, 0xabcd

    /* A loop with a jump back, the delay slots are executed */
    mov     r1, 0
    mov     r2, 5
    mov     r3, 5
    mov     r4, 5
    mov     r13, 1f
1:  add     r1, r1, 1
    sub.f   r2, r2, 1
    beq.d   2f
    sub     r3, r3, 1
    j.d     [r13]
    sub     r4, r4, 1
2:  check   r1, 5
    check   r2, 0
    check   r3, 0
    check   r4, 1

/* JLI_S is only in ARCv2 HS */
#ifdef __ARCHS__
    /* jli_s u10: blink = pc + 2, pc = jli_base + (u10 << 2) */
    set_jli_base primary_table
    test_jli 0, 0
    test_jli 1, 1
    test_jli 2, 2
    test_jli 7, 7
    test_jli 15, 15
    test_jli 20, 20
    test_jli 31, 31

    /* Far entries: jli_base is set so that far_slot is the entry */
    .irp idx, 64, 255, 256, 511, 512, 1023
    set_jli_base "far_slot - (\idx << 2)"
    test_jli \idx, 0xfa70fa70
    .endr

    /* blink is the address after jli_s */
    set_jli_base primary_table
    jli_s   16
.Lblink:
    check   r3, .Lblink

    /* jli_base can be changed */
    set_jli_base primary_table + 4
    test_jli 5, 6
    set_jli_base primary_table + 40
    test_jli 3, 13
    set_jli_base primary_table
    test_jli 0, 0

    /* The two low bits of jli_base are not used */
    set_jli_base primary_table + 1
    lr      r1, [jli_base]
    check   r1, primary_table
    set_jli_base primary_table + 2
    lr      r1, [jli_base]
    check   r1, primary_table
    set_jli_base primary_table + 3
    lr      r1, [jli_base]
    check   r1, primary_table

    /* The registers and the flags are not changed */
    set_jli_base primary_table
    mov     r8, 0x12345678
    mov     r9, 0xaaaa5555
    mov     r13, 0xbadcafe0
    set_flags F_N | F_C
    jli_s   17
    check_flags F_N | F_C
    check   r8, 0x12345678
    check   r9, 0xaaaa5555
    check   r13, 0xbadcafe0
    set_flags F_N | F_V
    jli_s   17
    check_flags F_N | F_V

    /* A jli_s in the handler of a jli_s */
    mov     r6, 0
    mov     r0, 0
    jli_s   18
    check   r6, 0xbabe
    check   r0, 0xc0de0019
#endif

    test_end

#ifdef __ARCHS__
/*
 * The table of jli_s: the entries are branches. The entries 0..15 and
 * 20..31 set r0 to the number of the entry and return. The entry 16 saves
 * blink in r3, 17 returns, 18 calls the entry 19, which sets r6 and r0.
 */
    .p2align 2
far_slot:
    b       .Lfar
    .p2align 2
primary_table:
    .irp i, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
    b       .Lh\i
    .endr
    b       .Lblink_capture
    b       .Lquiet
    b       .Louter
    b       .Linner
    .irp i, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31
    b       .Lh\i
    .endr

    .irp i, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31
.Lh\i:
    mov     r0, \i
    j       [blink]
    .endr
.Lfar:
    mov     r0, 0xfa70fa70
    j       [blink]
.Lblink_capture:
    mov     r3, blink
    j       [blink]
.Lquiet:
    j       [blink]
.Louter:
    st.aw   blink, [sp, -4]
    jli_s   19
    ld.ab   blink, [sp, 4]
    j       [blink]
.Linner:
    mov     r6, 0xbabe
    mov     r0, 0xc0de0019
    j       [blink]
#endif
