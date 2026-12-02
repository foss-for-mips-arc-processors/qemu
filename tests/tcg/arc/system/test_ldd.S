/*
 * LDD: load a 64-bit pair into the registers d and d + 1
 */

#include "macros.inc"

/* Load a pair: d is an even register, d1 is d + 1, b is read_buf + boff */
.macro test_ldd insn, d, d1, b, off, boff, lo, hi, bexp=
    mov     \d, POISON
    mov     \d1, POISON
    mov     \b, read_buf + \boff
    set_flags F_ZNCV
    \insn   \d, [\b, \off]
    check_flags F_ZNCV
    check   \d, \lo
    check   \d1, \hi
    .ifb \bexp
    check   \b, read_buf + \boff
    .else
    check   \b, read_buf + \bexp
    .endif
.endm

/* The same with a register offset c */
.macro test_ldd_rr insn, d, d1, b, c, boff, cval, lo, hi, bexp=
    mov     \d, POISON
    mov     \d1, POISON
    mov     \b, read_buf + \boff
    mov     \c, \cval
    set_flags F_ZNCV
    \insn   \d, [\b, \c]
    check_flags F_ZNCV
    check   \d, \lo
    check   \d1, \hi
    check   \c, \cval
    .ifb \bexp
    check   \b, read_buf + \boff
    .else
    check   \b, read_buf + \bexp
    .endif
.endm

    test_begin

#if defined(__ARCHS__) || (defined(__ARCV3__) && !defined(__ARC64_ARCH64__))
    /* ldd a, [b, s9] */
    test_ldd ldd, r2, r3, r1, 0, 0, 0x04030201, 0x08070605
    test_ldd ldd, r2, r3, r1, 8, 0, 0x0c0b0a09, 0x100f0e0d
    test_ldd ldd, r2, r3, r1, -8, 8, 0x04030201, 0x08070605
    test_ldd ldd, r2, r3, r1, 248, 0, 0xfcfbfaf9, 0xcafe8000
    test_ldd ldd, r2, r3, r1, -256, 256, 0x04030201, 0x08070605
    test_ldd ldd, r4, r5, r6, 16, 0, 0x14131211, 0x18171615
    test_ldd ldd, r10, r11, r12, 24, 0, 0x1c1b1a19, 0x201f1e1d
    test_ldd ldd, r14, r15, r1, 32, 0, 0x24232221, 0x28272625
    test_ldd ldd.di, r2, r3, r1, 24, 0, 0x1c1b1a19, 0x201f1e1d

    /* .a: the base is updated before the load */
    test_ldd ldd.a, r2, r3, r1, 8, 0, 0x0c0b0a09, 0x100f0e0d, 8
    test_ldd ldd.a, r2, r3, r1, -16, 16, 0x04030201, 0x08070605, 0
    test_ldd ldd.a, r4, r5, r6, 248, 0, 0xfcfbfaf9, 0xcafe8000, 248

    /* .ab: the base is updated after the load */
    test_ldd ldd.ab, r2, r3, r1, 8, 0, 0x04030201, 0x08070605, 8
    test_ldd ldd.ab, r2, r3, r1, -8, 16, 0x14131211, 0x18171615, 8
    test_ldd ldd.ab, r4, r5, r6, 248, 0, 0x04030201, 0x08070605, 248
    /* A walk through the pairs */
    mov     r1, read_buf
    ldd.ab  r2, [r1, 8]
    check   r2, 0x04030201
    check   r3, 0x08070605
    check   r1, read_buf + 8
    ldd.ab  r2, [r1, 8]
    check   r2, 0x0c0b0a09
    check   r3, 0x100f0e0d
    check   r1, read_buf + 16
    ldd.ab  r2, [r1, 8]
    check   r2, 0x14131211
    check   r3, 0x18171615
    check   r1, read_buf + 24

    /* .as: the offset is scaled and the base is not changed */
    test_ldd ldd.as, r2, r3, r1, 2, 0, 0x0c0b0a09, 0x100f0e0d
    test_ldd ldd.as, r2, r3, r1, 4, 0, 0x14131211, 0x18171615
    test_ldd ldd.as, r2, r3, r1, 62, 0, 0xfcfbfaf9, 0xcafe8000
    test_ldd ldd.as, r2, r3, r1, -2, 8, 0x04030201, 0x08070605

    /* ldd a, [b, c] */
    test_ldd_rr ldd, r2, r3, r1, r6, 0, 0, 0x04030201, 0x08070605
    test_ldd_rr ldd, r2, r3, r1, r6, 0, 8, 0x0c0b0a09, 0x100f0e0d
    test_ldd_rr ldd, r2, r3, r1, r6, 16, -8, 0x0c0b0a09, 0x100f0e0d
    test_ldd_rr ldd, r2, r3, r1, r6, 0, 248, 0xfcfbfaf9, 0xcafe8000
    test_ldd_rr ldd, r4, r5, r10, r14, 8, 8, 0x14131211, 0x18171615
    test_ldd_rr ldd.di, r2, r3, r1, r6, 0, 16, 0x14131211, 0x18171615
    test_ldd_rr ldd.a, r2, r3, r1, r6, 0, 8, 0x0c0b0a09, 0x100f0e0d, 8
    test_ldd_rr ldd.a, r2, r3, r1, r6, 16, -8, 0x0c0b0a09, 0x100f0e0d, 8
    test_ldd_rr ldd.ab, r2, r3, r1, r6, 0, 8, 0x04030201, 0x08070605, 8
    test_ldd_rr ldd.ab, r2, r3, r1, r6, 16, -8, 0x14131211, 0x18171615, 8
    test_ldd_rr ldd.as, r2, r3, r1, r6, 0, 2, 0x0c0b0a09, 0x100f0e0d
    test_ldd_rr ldd.as, r2, r3, r1, r6, 0, 62, 0xfcfbfaf9, 0xcafe8000
    /* A walk through the pairs */
    mov     r1, read_buf
    mov     r6, 8
    ldd.ab  r2, [r1, r6]
    check   r2, 0x04030201
    ldd.ab  r2, [r1, r6]
    check   r2, 0x0c0b0a09
    ldd.ab  r2, [r1, r6]
    check   r2, 0x14131211
    check   r3, 0x18171615
    check   r1, read_buf + 24

    /* Aliasing: the base is the destination pair */
    mov     r2, read_buf
    ldd     r2, [r2, 0]
    check   r2, 0x04030201
    check   r3, 0x08070605
    mov     r3, read_buf
    ldd     r2, [r3, 8]
    check   r2, 0x0c0b0a09
    check   r3, 0x100f0e0d
    /* The loaded value wins over the update of the base */
    mov     r2, read_buf
    ldd.ab  r2, [r2, 8]
    check   r2, 0x04030201
    check   r3, 0x08070605
    mov     r2, 0
    mov     r3, read_buf
    ldd.ab  r2, [r3, 8]
    check   r2, 0x04030201
    check   r3, 0x08070605
    mov     r2, read_buf
    ldd.a   r2, [r2, 8]
    check   r2, 0x0c0b0a09
    check   r3, 0x100f0e0d
    mov     r2, 0
    mov     r3, read_buf
    ldd.a   r2, [r3, 16]
    check   r2, 0x14131211
    check   r3, 0x18171615

    /* The low word is from the lower address */
    test_ldd ldd, r4, r5, r1, 16, 0, 0x14131211, 0x18171615
#endif

    test_end

    define_bufs
