/*
 * LDDL: 128-bit load into a pair of 64-bit registers
 *
 * LDDL d, [b, off] loads d = mem[ea] and d+1 = mem[ea+8], d is even. The
 * addresses of the checks are 16-byte aligned if there is no comment.
 * .a updates the base before the load, .ab after the load, and .as
 * scales the offset by 8. LDDL has no .di.
 */

#include "macros64.inc"

    test_begin

    /* lddl a, [b, s9] */
    testl_ldd lddl, r4, r5, r2, 0, 0, 0x0807060504030201, 0x100f0e0d0c0b0a09
    testl_ldd lddl, r4, r5, r2, 16, 0, 0x1817161514131211, 0x201f1e1d1c1b1a19
    testl_ldd lddl, r4, r5, r2, 240, 0, 0xf8f7f6f5f4f3f2f1, 0xcafe8000fcfbfaf9
    testl_ldd lddl, r4, r5, r2, -16, 16, 0x0807060504030201, 0x100f0e0d0c0b0a09
    testl_ldd lddl, r4, r5, r2, -256, 256, 0x0807060504030201, 0x100f0e0d0c0b0a09
    testl_ldd lddl, r0, r1, r2, 32, 0, 0x2827262524232221, 0x302f2e2d2c2b2a29
    testl_ldd lddl, r12, r13, r14, 48, 0, 0x3837363534333231, 0x403f3e3d3c3b3a39
    testl_ldd lddl, r6, r7, r3, 64, 0, 0x4847464544434241, 0x504f4e4d4c4b4a49

    /* .a: the base is updated before the load */
    testl_ldd lddl.a, r4, r5, r2, 16, 0, 0x1817161514131211, 0x201f1e1d1c1b1a19, 16
    testl_ldd lddl.a, r4, r5, r2, -16, 32, 0x1817161514131211, 0x201f1e1d1c1b1a19, 16
    testl_ldd lddl.a, r4, r5, r2, 240, 0, 0xf8f7f6f5f4f3f2f1, 0xcafe8000fcfbfaf9, 240

    /* .ab: the base is updated after the load */
    testl_ldd lddl.ab, r4, r5, r2, 16, 0, 0x0807060504030201, 0x100f0e0d0c0b0a09, 16
    testl_ldd lddl.ab, r4, r5, r2, -16, 32, 0x2827262524232221, 0x302f2e2d2c2b2a29, 16
    testl_ldd lddl.ab, r4, r5, r2, 32, 16, 0x1817161514131211, 0x201f1e1d1c1b1a19, 48

    /* .as: the offset is scaled by 8 and the base is not changed */
    testl_ldd lddl.as, r4, r5, r2, 2, 0, 0x1817161514131211, 0x201f1e1d1c1b1a19
    testl_ldd lddl.as, r4, r5, r2, 4, 0, 0x2827262524232221, 0x302f2e2d2c2b2a29
    testl_ldd lddl.as, r4, r5, r2, 30, 0, 0xf8f7f6f5f4f3f2f1, 0xcafe8000fcfbfaf9
    testl_ldd lddl.as, r4, r5, r2, -2, 32, 0x1817161514131211, 0x201f1e1d1c1b1a19

    /* lddl a, [b, c] */
    testl_ldd_rr lddl, r4, r5, r2, r3, 0, 0, 0x0807060504030201, 0x100f0e0d0c0b0a09
    testl_ldd_rr lddl, r4, r5, r2, r3, 0, 16, 0x1817161514131211, 0x201f1e1d1c1b1a19
    testl_ldd_rr lddl, r4, r5, r2, r3, 0, 240, 0xf8f7f6f5f4f3f2f1, 0xcafe8000fcfbfaf9
    testl_ldd_rr lddl, r4, r5, r2, r3, 32, -16, 0x1817161514131211, 0x201f1e1d1c1b1a19
    testl_ldd_rr lddl, r4, r5, r2, r3, 256, -256, 0x0807060504030201, 0x100f0e0d0c0b0a09
    testl_ldd_rr lddl, r12, r13, r14, r15, 16, 16, 0x2827262524232221, 0x302f2e2d2c2b2a29
    testl_ldd_rr lddl.a, r4, r5, r2, r3, 0, 16, 0x1817161514131211, 0x201f1e1d1c1b1a19, 16
    testl_ldd_rr lddl.a, r4, r5, r2, r3, 48, -32, 0x1817161514131211, 0x201f1e1d1c1b1a19, 16
    testl_ldd_rr lddl.ab, r4, r5, r2, r3, 0, 16, 0x0807060504030201, 0x100f0e0d0c0b0a09, 16
    testl_ldd_rr lddl.ab, r4, r5, r2, r3, 48, -32, 0x3837363534333231, 0x403f3e3d3c3b3a39, 16
    testl_ldd_rr lddl.as, r4, r5, r2, r3, 0, 2, 0x1817161514131211, 0x201f1e1d1c1b1a19
    testl_ldd_rr lddl.as, r4, r5, r2, r3, 0, 30, 0xf8f7f6f5f4f3f2f1, 0xcafe8000fcfbfaf9
    testl_ldd_rr lddl.as, r4, r5, r2, r3, 32, -2, 0x1817161514131211, 0x201f1e1d1c1b1a19

    /* A walk through the pairs with .ab */
    movl    r2, read_buf
    lddl.ab r4, [r2, 16]
    checkl  r4, 0x0807060504030201
    checkl  r5, 0x100f0e0d0c0b0a09
    lddl.ab r4, [r2, 16]
    checkl  r4, 0x1817161514131211
    checkl  r5, 0x201f1e1d1c1b1a19
    checkl_addr r2, read_buf + 32

    /* The first register of the pair is the base: the load wins */
    movl    r2, read_buf
    lddl    r2, [r2, 16]
    checkl  r2, 0x1817161514131211
    checkl  r3, 0x201f1e1d1c1b1a19
    /* The second register of the pair is the base: the load wins */
    movl    r3, read_buf
    lddl    r2, [r3, 32]
    checkl  r2, 0x2827262524232221
    checkl  r3, 0x302f2e2d2c2b2a29
    /* The same with the write-back of the base */
    movl    r2, read_buf
    lddl.ab r2, [r2, 16]
    checkl  r2, 0x0807060504030201
    checkl  r3, 0x100f0e0d0c0b0a09
    movl    r3, read_buf
    li64    r2, 0
    lddl.ab r2, [r3, 16]
    checkl  r2, 0x0807060504030201
    checkl  r3, 0x100f0e0d0c0b0a09

    /* The flags are not changed, with all the flags clear too */
    movl    r2, read_buf
    set_flags 0
    lddl    r4, [r2, 16]
    check_flags 0
    checkl  r4, 0x1817161514131211

    /* Addresses that are not 16-byte aligned, STATUS32.AD is set by crt0 */
    testl_ldd lddl, r4, r5, r2, 8, 0, 0x100f0e0d0c0b0a09, 0x1817161514131211
    testl_ldd lddl, r4, r5, r2, 1, 0, 0x0908070605040302, 0x11100f0e0d0c0b0a
    testl_ldd lddl, r4, r5, r2, 12, 0, 0x14131211100f0e0d, 0x1c1b1a1918171615

    test_end

    define_bufs
