/*
 * LDL: 64-bit load
 */

#include "macros64.inc"

    test_begin

    /* ldl a, [b, s9] */
    testl_ld ldl, r1, r2, 0, 0, 0x0807060504030201
    testl_ld ldl, r1, r2, 8, 0, 0x100f0e0d0c0b0a09
    testl_ld ldl, r1, r2, 120, 0, 0x807f7e7d7c7b7a79
    testl_ld ldl, r1, r2, 248, 0, 0xcafe8000fcfbfaf9
    testl_ld ldl, r1, r2, -8, 8, 0x0807060504030201
    testl_ld ldl, r1, r2, -256, 256, 0x0807060504030201
    testl_ld ldl, r12, r13, 16, 0, 0x1817161514131211

    /* .a: the base is updated before the load */
    testl_ld ldl.a, r1, r2, 8, 0, 0x100f0e0d0c0b0a09, 8
    testl_ld ldl.a, r1, r2, -8, 16, 0x100f0e0d0c0b0a09, 8
    testl_ld ldl.a, r1, r2, 248, 0, 0xcafe8000fcfbfaf9, 248

    /* .ab: the base is updated after the load */
    testl_ld ldl.ab, r1, r2, 8, 0, 0x0807060504030201, 8
    testl_ld ldl.ab, r1, r2, -8, 16, 0x1817161514131211, 8
    testl_ld ldl.ab, r1, r2, 16, 8, 0x100f0e0d0c0b0a09, 24

    /* .as: the offset is scaled by 8 and the base is not changed */
    testl_ld ldl.as, r1, r2, 1, 0, 0x100f0e0d0c0b0a09
    testl_ld ldl.as, r1, r2, 2, 0, 0x1817161514131211
    testl_ld ldl.as, r1, r2, 31, 0, 0xcafe8000fcfbfaf9
    testl_ld ldl.as, r1, r2, -2, 24, 0x100f0e0d0c0b0a09

    /* ldl a, [b, c] */
    testl_ld_rr ldl, r1, r2, r3, 0, 0, 0x0807060504030201
    testl_ld_rr ldl, r1, r2, r3, 0, 8, 0x100f0e0d0c0b0a09
    testl_ld_rr ldl, r1, r2, r3, 0, 248, 0xcafe8000fcfbfaf9
    testl_ld_rr ldl, r1, r2, r3, 16, -8, 0x100f0e0d0c0b0a09
    testl_ld_rr ldl, r1, r2, r3, 256, -256, 0x0807060504030201
    testl_ld_rr ldl, r12, r13, r14, 8, 8, 0x1817161514131211
    testl_ld_rr ldl.a, r1, r2, r3, 0, 8, 0x100f0e0d0c0b0a09, 8
    testl_ld_rr ldl.a, r1, r2, r3, 24, -16, 0x100f0e0d0c0b0a09, 8
    testl_ld_rr ldl.ab, r1, r2, r3, 0, 8, 0x0807060504030201, 8
    testl_ld_rr ldl.ab, r1, r2, r3, 24, -16, 0x201f1e1d1c1b1a19, 8
    testl_ld_rr ldl.as, r1, r2, r3, 0, 1, 0x100f0e0d0c0b0a09
    testl_ld_rr ldl.as, r1, r2, r3, 0, 31, 0xcafe8000fcfbfaf9
    testl_ld_rr ldl.as, r1, r2, r3, 24, -2, 0x100f0e0d0c0b0a09

    /* A walk through the doublewords with .ab */
    movl    r2, read_buf
    ldl.ab  r1, [r2, 8]
    checkl  r1, 0x0807060504030201
    ldl.ab  r1, [r2, 8]
    checkl  r1, 0x100f0e0d0c0b0a09
    ldl.ab  r1, [r2, 8]
    checkl  r1, 0x1817161514131211
    checkl_addr r2, read_buf + 24

    /* The destination is a source: the loaded value is the result */
    movl    r1, read_buf
    ldl     r1, [r1, 8]
    checkl  r1, 0x100f0e0d0c0b0a09
    movl    r1, read_buf
    movl    r2, 16
    ldl     r2, [r1, r2]
    checkl  r2, 0x1817161514131211

    /* Unaligned accesses, STATUS32.AD is set by crt0 */
    testl_ld ldl, r1, r2, 1, 0, 0x0908070605040302
    testl_ld ldl, r1, r2, 4, 0, 0x0c0b0a0908070605
    testl_ld ldl, r1, r2, 7, 0, 0x0f0e0d0c0b0a0908
    testl_ld ldl, r1, r2, 241, 0, 0xf9f8f7f6f5f4f3f2
    testl_ld ldl.a, r1, r2, 3, 0, 0x0b0a090807060504, 3
    testl_ld ldl.ab, r1, r2, 5, 1, 0x0908070605040302, 6
    testl_ld_rr ldl, r1, r2, r3, 0, 1, 0x0908070605040302

    test_end

    define_bufs
