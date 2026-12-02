/*
 * PUSHL_S, POPL_S, PUSHDL_S and POPDL_S: 64-bit push and pop
 *
 * PUSHL_S b: sp = sp - 8, mem[sp] = b. POPL_S b: b = mem[sp], sp = sp + 8.
 * PUSHDL_S b and POPDL_S b use the pair b, b+1 and 16 bytes: b is at sp
 * and b+1 is at sp + 8. The register of the pair is r0-r3 or r12-r15
 * (even), or blink for the single push and pop.
 */

#include "macros64.inc"

    test_begin

    /* pushl_s: sp = sp - 8 */
    clear_write_buf
    movl    sp, write_buf + 128
    li64    r1, 0xaabbccdd11223344
    test_nf pushl_s r1
    checkl_addr sp, write_buf + 120
    checkl_mem ldl, 120, 0xaabbccdd11223344
    checkl  r1, 0xaabbccdd11223344
    li64    r12, 0x8000000000000001
    test_nf pushl_s r12
    checkl_addr sp, write_buf + 112
    checkl_mem ldl, 112, 0x8000000000000001
    li64    r15, 0x7fffffffffffffff
    test_nf pushl_s r15
    checkl_addr sp, write_buf + 104
    checkl_mem ldl, 104, 0x7fffffffffffffff
    li64    blink, 0x0123456789abcdef
    test_nf pushl_s blink
    checkl_addr sp, write_buf + 96
    checkl_mem ldl, 96, 0x0123456789abcdef
    /* The earlier values are still there */
    checkl_mem ldl, 120, 0xaabbccdd11223344
    checkl_mem ldl, 128, 0

    /* popl_s: b = mem[sp], sp = sp + 8 */
    li64    r0, 0
    test_nf popl_s r0
    checkl_addr sp, write_buf + 104
    checkl  r0, 0x0123456789abcdef
    test_nf popl_s r3
    checkl_addr sp, write_buf + 112
    checkl  r3, 0x7fffffffffffffff
    test_nf popl_s r13
    checkl  r13, 0x8000000000000001
    li64    blink, 0
    test_nf popl_s blink
    checkl_addr sp, write_buf + 128
    checkl  blink, 0xaabbccdd11223344

    /* LIFO order */
    clear_write_buf
    movl    sp, write_buf + 128
    li64    r1, 0x1111
    li64    r2, 0x2222
    test_nf pushl_s r1
    test_nf pushl_s r2
    test_nf popl_s r3
    test_nf popl_s r14
    checkl  r3, 0x2222
    checkl  r14, 0x1111
    checkl_addr sp, write_buf + 128
    /* The register is the same: push, change and pop */
    li64    r1, 0xcafe0000babe0001
    test_nf pushl_s r1
    li64    r1, 0
    test_nf popl_s r1
    checkl  r1, 0xcafe0000babe0001
    checkl_addr sp, write_buf + 128

    /* popl_s of a value stored with stl */
    clear_write_buf
    movl    sp, write_buf + 64
    testl_st_i stl, -1, r2, 64, 0
    test_nf popl_s r2
    checkl  r2, 0xffffffffffffffff
    checkl_addr sp, write_buf + 72

    /* pushdl_s: sp = sp - 16, b is at sp and b+1 is at sp + 8 */
    clear_write_buf
    movl    sp, write_buf + 128
    li64    r0, 0x1716151413121110
    li64    r1, 0x1f1e1d1c1b1a1918
    test_nf pushdl_s r0
    checkl_addr sp, write_buf + 112
    checkl_mem ldl, 112, 0x1716151413121110
    checkl_mem ldl, 120, 0x1f1e1d1c1b1a1918
    checkl  r0, 0x1716151413121110
    checkl  r1, 0x1f1e1d1c1b1a1918
    li64    r12, 0xaaaa0001bbbb0002
    li64    r13, 0xcccc0003dddd0004
    test_nf pushdl_s r12
    checkl_addr sp, write_buf + 96
    checkl_mem ldl, 96, 0xaaaa0001bbbb0002
    checkl_mem ldl, 104, 0xcccc0003dddd0004
    li64    r2, 0x2020202020202020
    li64    r3, 0x3030303030303030
    test_nf pushdl_s r2
    checkl_addr sp, write_buf + 80
    checkl_mem ldl, 80, 0x2020202020202020
    checkl_mem ldl, 88, 0x3030303030303030
    li64    r14, 0x1414141414141414
    li64    r15, 0x1515151515151515
    test_nf pushdl_s r14
    checkl_mem ldl, 64, 0x1414141414141414
    checkl_mem ldl, 72, 0x1515151515151515

    /* popdl_s: b = mem[sp], b+1 = mem[sp + 8], sp = sp + 16 */
    test_nf popdl_s r0
    checkl_addr sp, write_buf + 80
    checkl  r0, 0x1414141414141414
    checkl  r1, 0x1515151515151515
    test_nf popdl_s r12
    checkl_addr sp, write_buf + 96
    checkl  r12, 0x2020202020202020
    checkl  r13, 0x3030303030303030
    test_nf popdl_s r2
    checkl  r2, 0xaaaa0001bbbb0002
    checkl  r3, 0xcccc0003dddd0004
    test_nf popdl_s r14
    checkl_addr sp, write_buf + 128
    checkl  r14, 0x1716151413121110
    checkl  r15, 0x1f1e1d1c1b1a1918

    /* A pair can go to another pair */
    clear_write_buf
    movl    sp, write_buf + 128
    li64    r0, 0x1000000000000001
    li64    r1, 0x2000000000000002
    test_nf pushdl_s r0
    li64    r0, 0
    li64    r1, 0
    test_nf popdl_s r12
    checkl  r12, 0x1000000000000001
    checkl  r13, 0x2000000000000002
    checkl  r0, 0
    checkl  r1, 0
    checkl_addr sp, write_buf + 128

    /* pushl_s and popdl_s: the order in memory */
    clear_write_buf
    movl    sp, write_buf + 128
    li64    r1, 0x1111111111111111
    li64    r2, 0x2222222222222222
    test_nf pushl_s r2
    test_nf pushl_s r1
    test_nf popdl_s r4
    checkl  r4, 0x1111111111111111
    checkl  r5, 0x2222222222222222
    checkl_addr sp, write_buf + 128

    test_end

    define_bufs
