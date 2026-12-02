/*
 * PUSH_S and POP_S: 16-bit push and pop of b or blink
 *
 * push_s: sp = sp - 4, mem[sp] = b. pop_s: b = mem[sp], sp = sp + 4. The
 * register b is r0-r3, r12-r15 or blink.
 */

#include "macros.inc"

/* push_s r: sp must be write_buf + spexp after the push */
.macro test_push r, val, spexp
    mov     \r, \val
    set_flags F_ZNCV
    push_s  \r
    check_flags F_ZNCV
    check   sp, write_buf + \spexp
    check   \r, \val
.endm

/* pop_s r: the value r is exp and sp must be write_buf + spexp */
.macro test_pop r, spexp, exp
    mov     \r, POISON
    set_flags F_ZNCV
    pop_s   \r
    check_flags F_ZNCV
    check   sp, write_buf + \spexp
    check   \r, \exp
.endm

    test_begin

#ifndef __ARC64_ARCH64__
    /* push_s b, pop_s b: sp is the top of a stack in write_buf */
    clear_write_buf
    mov     sp, write_buf + 64
    test_push r1, 0xcafebabe, 60
    check_mem ld, 60, 0xcafebabe
    check_mem ld, 56, 0
    check_mem ld, 64, 0
    test_pop r2, 64, 0xcafebabe
    mov     sp, r23

    /* The stack is last-in first-out: r0-r3 */
    clear_write_buf
    mov     sp, write_buf + 64
    test_push r0, 0x11111111, 60
    test_push r1, 0x22222222, 56
    test_push r2, 0x33333333, 52
    test_push r3, 0x44444444, 48
    check_mem ld, 60, 0x11111111
    check_mem ld, 56, 0x22222222
    check_mem ld, 52, 0x33333333
    check_mem ld, 48, 0x44444444
    test_pop r13, 52, 0x44444444
    test_pop r14, 56, 0x33333333
    test_pop r15, 60, 0x22222222
    test_pop r0, 64, 0x11111111
    mov     sp, r23

    /* r12-r15 are pushed and popped into r0-r3 */
    clear_write_buf
    mov     sp, write_buf + 64
    test_push r12, 0xaaaa0001, 60
    test_push r13, 0xaaaa0002, 56
    test_push r14, 0xaaaa0003, 52
    test_push r15, 0xaaaa0004, 48
    test_pop r0, 52, 0xaaaa0004
    test_pop r1, 56, 0xaaaa0003
    test_pop r2, 60, 0xaaaa0002
    test_pop r3, 64, 0xaaaa0001
    mov     sp, r23

    /* The register b is also the one that was pushed */
    clear_write_buf
    mov     sp, write_buf + 64
    test_push r1, 0x12345678, 60
    test_pop r1, 64, 0x12345678
    mov     sp, r23

    /* push_s blink, pop_s blink */
    clear_write_buf
    mov     sp, write_buf + 64
    test_push blink, 0xdeadbeef, 60
    check_mem ld, 60, 0xdeadbeef
    test_pop blink, 64, 0xdeadbeef
    mov     sp, r23

    /* A register is pushed and popped into blink, and blink into a register */
    clear_write_buf
    mov     sp, write_buf + 64
    mov     r0, 0x12345678
    mov     blink, 0
    push_s  r0
    pop_s   blink
    check   blink, 0x12345678
    mov     blink, 0xfeedface
    mov     r0, 0
    push_s  blink
    pop_s   r0
    check   r0, 0xfeedface
    check   sp, write_buf + 64
    mov     sp, r23

    /* Both: blink and a register are pushed in a row */
    clear_write_buf
    mov     sp, write_buf + 64
    mov     blink, 0xb11b0001
    mov     r1, 0xb11b0002
    push_s  blink
    push_s  r1
    check_mem ld, 60, 0xb11b0001
    check_mem ld, 56, 0xb11b0002
    pop_s   r2
    pop_s   r3
    check   r2, 0xb11b0002
    check   r3, 0xb11b0001
    check   sp, write_buf + 64
    mov     sp, r23
#endif

    test_end

    define_bufs
