/*
 * STD: store the pair of registers c and c + 1 as a 64-bit value
 */

#include "macros.inc"

/* Store a pair: src is an even register, src1 is src + 1, b is write_buf + boff */
.macro test_std insn, src, src1, b, off, boff, lo, hi, bexp=
    mov     \src, \lo
    mov     \src1, \hi
    mov     \b, write_buf + \boff
    set_flags F_ZNCV
    \insn   \src, [\b, \off]
    check_flags F_ZNCV
    check   \src, \lo
    check   \src1, \hi
    .ifb \bexp
    check   \b, write_buf + \boff
    .else
    check   \b, write_buf + \bexp
    .endif
.endm

/* Store a constant: imm is a w6 constant or a LIMM */
.macro test_std_i insn, imm, b, off, boff, bexp=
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

/* Check a 64-bit value in memory */
.macro check_mem64 off, lo, hi
    check_mem ld, \off, \lo
    check_mem ld, \off + 4, \hi
.endm

    test_begin

#if defined(__ARCHS__) || (defined(__ARCV3__) && !defined(__ARC64_ARCH64__))
    /* std c, [b, s9] */
    clear_write_buf
    test_std std, r2, r3, r1, 0, 0, 0x11110001, 0x22220002
    check_mem64 0, 0x11110001, 0x22220002
    test_std std, r2, r3, r1, 8, 0, 0x11110003, 0x22220004
    check_mem64 8, 0x11110003, 0x22220004
    test_std std, r2, r3, r1, -8, 8, 0x11110005, 0x22220006
    check_mem64 0, 0x11110005, 0x22220006
    test_std std, r2, r3, r1, 248, 0, 0x1111003f, 0x22220040
    check_mem64 248, 0x1111003f, 0x22220040
    test_std std, r2, r3, r1, -256, 256, 0x33330001, 0x44440002
    check_mem64 0, 0x33330001, 0x44440002
    test_std std, r4, r5, r6, 16, 0, 0x55550001, 0x66660002
    check_mem64 16, 0x55550001, 0x66660002
    test_std std, r14, r15, r12, 24, 0, 0x77770001, 0x88880002
    check_mem64 24, 0x77770001, 0x88880002
    /* The high word is stored and the neighbours are not changed */
    clear_write_buf
    test_std std, r2, r3, r1, 24, 0, 0x42420001, 0x42420002
    check_mem64 24, 0x42420001, 0x42420002
    check_mem ld, 16, 0
    check_mem ld, 20, 0
    check_mem ld, 32, 0
    check_mem ld, 36, 0
    test_std std, r2, r3, r1, 16, 0, 0xaaaa0000, 0x5555ffff
    check_mem64 16, 0xaaaa0000, 0x5555ffff
    check_mem64 24, 0x42420001, 0x42420002
    test_std std.di, r2, r3, r1, 48, 0, 0x55550001, 0x66660002
    check_mem64 48, 0x55550001, 0x66660002

    /* .a: the base is updated before the store */
    clear_write_buf
    test_std std.a, r2, r3, r1, 8, 0, 0x77770001, 0x88880002, 8
    check_mem64 8, 0x77770001, 0x88880002
    test_std std.a, r2, r3, r1, -16, 32, 0x99990001, 0xaaaa0002, 16
    check_mem64 16, 0x99990001, 0xaaaa0002

    /* .ab: the base is updated after the store */
    clear_write_buf
    test_std std.ab, r2, r3, r1, 8, 0, 0xbbbb0001, 0xcccc0002, 8
    check_mem64 0, 0xbbbb0001, 0xcccc0002
    test_std std.ab, r2, r3, r1, -8, 32, 0xdddd0001, 0xeeee0002, 24
    check_mem64 32, 0xdddd0001, 0xeeee0002
    /* A walk through the pairs */
    clear_write_buf
    mov     r1, write_buf
    mov     r2, 0xbbbb0001
    mov     r3, 0xcccc0002
    std.ab  r2, [r1, 8]
    mov     r2, 0xbbbb0003
    mov     r3, 0xcccc0004
    std.ab  r2, [r1, 8]
    mov     r2, 0xbbbb0005
    mov     r3, 0xcccc0006
    std.ab  r2, [r1, 8]
    check   r1, write_buf + 24
    check_mem64 0, 0xbbbb0001, 0xcccc0002
    check_mem64 8, 0xbbbb0003, 0xcccc0004
    check_mem64 16, 0xbbbb0005, 0xcccc0006

    /* .as: the offset is scaled and the base is not changed */
    clear_write_buf
    test_std std.as, r2, r3, r1, 2, 0, 0x12340001, 0x56780002
    check_mem64 8, 0x12340001, 0x56780002
    test_std std.as, r2, r3, r1, -2, 16, 0x12340007, 0x56780008
    check_mem64 8, 0x12340007, 0x56780008
    test_std std.as, r2, r3, r1, 10, 0, 0x12340009, 0x5678000a
    check_mem64 40, 0x12340009, 0x5678000a

    /* std w6, [b, s9]: w6 is sign-extended to 64 bits */
    clear_write_buf
    test_std_i std, 0, r1, 0, 0
    check_mem64 0, 0, 0
    test_std_i std, 31, r1, 8, 0
    check_mem64 8, 31, 0
    test_std_i std, 5, r1, 16, 0
    check_mem64 16, 5, 0
    test_std_i std, -1, r1, 24, 0
    check_mem64 24, 0xffffffff, 0xffffffff
    test_std_i std, -32, r1, 32, 0
    check_mem64 32, 0xffffffe0, 0xffffffff
    test_std_i std, -10, r1, 40, 0
    check_mem64 40, 0xfffffff6, 0xffffffff
    clear_write_buf
    test_std_i std.a, 7, r1, 56, 0, 56
    check_mem64 56, 7, 0
    test_std_i std.ab, -7, r1, 8, 64, 72
    check_mem64 64, 0xfffffff9, 0xffffffff
    test_std_i std.as, 13, r1, 20, 0
    check_mem64 80, 13, 0
    test_std_i std.as, -3, r1, 22, 0
    check_mem64 88, 0xfffffffd, 0xffffffff
    test_std_i std.di, -3, r1, 96, 0
    check_mem64 96, 0xfffffffd, 0xffffffff

    /* std LIMM, [b, s9]: the LIMM is sign-extended to 64 bits */
    clear_write_buf
    test_std_i std, 0x12345678, r1, 0, 0
    check_mem64 0, 0x12345678, 0
    test_std_i std, 0x7fffffff, r1, 8, 0
    check_mem64 8, 0x7fffffff, 0
    test_std_i std, 0x80000000, r1, 16, 0
    check_mem64 16, 0x80000000, 0xffffffff
    test_std_i std, 0xfffffb2e, r1, 24, 0
    check_mem64 24, 0xfffffb2e, 0xffffffff
    test_std_i std.a, 0xcafebabe, r1, 32, 0, 32
    check_mem64 32, 0xcafebabe, 0xffffffff
    test_std_i std.as, 0x0badf00d, r1, 10, 0
    check_mem64 40, 0x0badf00d, 0

    /* Aliasing: the base is in the source pair */
    clear_write_buf
    mov     r2, write_buf
    mov     r3, 0xaa55aa55
    std     r2, [r2, 0]
    check_mem64 0, write_buf, 0xaa55aa55
    mov     r2, 0x12340001
    mov     r3, write_buf + 8
    std     r2, [r3, 0]
    check_mem64 8, 0x12340001, write_buf + 8
    /* The stored value is the one before the update of the base */
    clear_write_buf
    mov     r2, write_buf
    mov     r3, 0xc0dec0de
    std.ab  r2, [r2, 8]
    check   r2, write_buf + 8
    check_mem64 0, write_buf, 0xc0dec0de
    mov     r2, 0x13570001
    mov     r3, write_buf + 16
    std.ab  r2, [r3, 8]
    check   r3, write_buf + 24
    check_mem64 16, 0x13570001, write_buf + 16
    mov     r2, write_buf + 24
    mov     r3, 0xfeedc0de
    std.a   r2, [r2, 8]
    check   r2, write_buf + 32
    check_mem64 32, write_buf + 24, 0xfeedc0de
#endif

    test_end

    define_bufs
