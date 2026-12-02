/*
 * LD, LDB, LDH and LD_S, LDB_S, LDH_S: loads
 */

#include "macros.inc"

    test_begin

    /* ld a, [b, s9] */
    test_ld ld, r1, r2, 0, 0, 0x04030201
    test_ld ld, r1, r2, 4, 0, 0x08070605
    test_ld ld, r1, r2, 124, 0, 0x807f7e7d
    test_ld ld, r1, r2, 248, 0, 0xfcfbfaf9
    test_ld ld, r1, r2, 252, 0, 0xcafe8000
    test_ld ld, r1, r2, -8, 8, 0x04030201
    test_ld ld, r1, r2, -256, 256, 0x04030201
    test_ld ld, r1, r1, 4, 0, 0x08070605, 0x08070605 - read_buf
    test_ld ld, r12, r13, 16, 0, 0x14131211
    test_ld ld.di, r1, r2, 8, 0, 0x0c0b0a09

    /* ldb, ldh: zero-extended */
    test_ld ldb, r1, r2, 0, 0, 0x01
    test_ld ldb, r1, r2, 127, 0, 0x80
    test_ld ldb, r1, r2, 252, 0, 0x00
    test_ld ldb, r1, r2, 253, 0, 0x80
    test_ld ldb, r1, r2, 255, 0, 0xca
    test_ld ldh, r1, r2, 0, 0, 0x0201
    test_ld ldh, r1, r2, 252, 0, 0x8000
    test_ld ldh, r1, r2, 254, 0, 0xcafe
    test_ld ldb.di, r1, r2, 3, 0, 0x04
    test_ld ldh.di, r1, r2, 6, 0, 0x0807

    /* ldb.x, ldh.x: sign-extended */
    test_ld ldb.x, r1, r2, 0, 0, 0x01
    test_ld ldb.x, r1, r2, 127, 0, 0xffffff80
    test_ld ldb.x, r1, r2, 253, 0, 0xffffff80
    test_ld ldb.x, r1, r2, 254, 0, 0xfffffffe
    test_ld ldb.x, r1, r2, 255, 0, 0xffffffca
    test_ld ldh.x, r1, r2, 0, 0, 0x0201
    test_ld ldh.x, r1, r2, 252, 0, 0xffff8000
    test_ld ldh.x, r1, r2, 254, 0, 0xffffcafe

    /* .a: the base is updated before the load */
    test_ld ld.a, r1, r2, 4, 0, 0x08070605, 4
    test_ld ld.a, r1, r2, -8, 12, 0x08070605, 4
    test_ld ld.a, r1, r2, 248, 0, 0xfcfbfaf9, 248
    test_ld ldb.a, r1, r2, 5, 0, 0x06, 5
    test_ld ldb.x.a, r1, r2, 127, 0, 0xffffff80, 127
    test_ld ldh.a, r1, r2, 6, 0, 0x0807, 6
    test_ld ldh.x.a, r1, r2, 252, 0, 0xffff8000, 252

    /* .ab: the base is updated after the load */
    test_ld ld.ab, r1, r2, 4, 0, 0x04030201, 4
    test_ld ld.ab, r1, r2, -4, 8, 0x0c0b0a09, 4
    test_ld ldb.ab, r1, r2, -1, 8, 0x09, 7
    test_ld ldb.x.ab, r1, r2, 3, 127, 0xffffff80, 130
    test_ld ldh.ab, r1, r2, 2, 0, 0x0201, 2
    test_ld ldh.x.ab, r1, r2, 2, 252, 0xffff8000, 254

    /* .as: the offset is scaled and the base is not changed */
    test_ld ld.as, r1, r2, 1, 0, 0x08070605
    test_ld ld.as, r1, r2, 31, 0, 0x807f7e7d
    test_ld ld.as, r1, r2, -2, 8, 0x04030201
    test_ld ldh.as, r1, r2, 1, 0, 0x0403
    test_ld ldh.as, r1, r2, 126, 0, 0x8000
    test_ld ldh.x.as, r1, r2, 126, 0, 0xffff8000

    /* ld a, [b, c] */
    test_ld_rr ld, r1, r2, r3, 0, 0, 0x04030201
    test_ld_rr ld, r1, r2, r3, 0, 4, 0x08070605
    test_ld_rr ld, r1, r2, r3, 0, 248, 0xfcfbfaf9
    test_ld_rr ld, r1, r2, r3, 0, 0x100, 0
    test_ld_rr ld, r12, r13, r14, 4, 4, 0x0c0b0a09
    test_ld_rr ld.di, r1, r2, r3, 0, 16, 0x14131211
    test_ld_rr ldb, r1, r2, r3, 0, 127, 0x80
    test_ld_rr ldb.x, r1, r2, r3, 0, 127, 0xffffff80
    test_ld_rr ldh, r1, r2, r3, 0, 252, 0x8000
    test_ld_rr ldh.x, r1, r2, r3, 0, 252, 0xffff8000
    test_ld_rr ld.a, r1, r2, r3, 0, 8, 0x0c0b0a09, 8
    test_ld_rr ld.ab, r1, r2, r3, 0, 8, 0x04030201, 8
    test_ld_rr ldb.ab, r1, r2, r3, 0, 3, 0x01, 3
    test_ld_rr ld.as, r1, r2, r3, 0, 1, 0x08070605
    test_ld_rr ldh.as, r1, r2, r3, 0, 1, 0x0403
    test_ld_rr ldh.as, r1, r2, r3, 0, 126, 0x8000
    test_ld_rr ldh.x.as, r1, r2, r3, 0, 126, 0xffff8000

/* A negative register offset is a 64-bit value on ARC64, mov is 32-bit */
#ifndef __ARC64_ARCH64__
    test_ld_rr ld, r1, r2, r3, 8, -8, 0x04030201
    test_ld_rr ld.a, r1, r2, r3, 16, -8, 0x0c0b0a09, 8
    test_ld_rr ld.ab, r1, r2, r3, 16, -8, 0x14131211, 8
#endif

    /* A walk through the words with .ab */
    mov     r2, read_buf
    ld.ab   r1, [r2, 4]
    check   r1, 0x04030201
    ld.ab   r1, [r2, 4]
    check   r1, 0x08070605
    ld.ab   r1, [r2, 4]
    check   r1, 0x0c0b0a09
    check   r2, read_buf + 12

    /* The destination is a source: the loaded value is the result */
    mov     r1, read_buf
    ld      r1, [r1, 4]
    check   r1, 0x08070605
    mov     r1, read_buf
    mov     r2, 8
    ld      r1, [r1, r2]
    check   r1, 0x0c0b0a09
    mov     r1, read_buf
    mov     r2, 8
    ld      r2, [r1, r2]
    check   r2, 0x0c0b0a09

/* Unaligned accesses, STATUS32.AD is set by crt0. ARC EM does not have them */
#ifndef __ARCEM__
    test_ld ld, r1, r2, 1, 0, 0x05040302
    test_ld ld, r1, r2, 2, 0, 0x06050403
    test_ld ld, r1, r2, 3, 0, 0x07060504
    test_ld ld, r1, r2, 250, 0, 0x8000fcfb
    test_ld ldh, r1, r2, 1, 0, 0x0302
    test_ld ldh.x, r1, r2, 253, 0, 0xfffffe80
    test_ld ld.a, r1, r2, 5, 0, 0x09080706, 5
    test_ld ld.ab, r1, r2, 1, 0, 0x04030201, 1
    test_ld_rr ld, r1, r2, r3, 0, 1, 0x05040302
    test_ld_rr ldh, r1, r2, r3, 0, 3, 0x0504
#endif

    /* ld_s a, [b, c]: the registers are r0-r3 and r12-r15 */
    test_ld_rr ld_s, r3, r1, r2, 0, 0, 0x04030201
    test_ld_rr ld_s, r3, r1, r2, 0, 4, 0x08070605
    test_ld_rr ld_s, r3, r1, r2, 0, 124, 0x807f7e7d
    test_ld_rr ld_s, r13, r12, r14, 8, 8, 0x14131211
    test_ld_rr ld_s, r0, r1, r2, 0, 4, 0x08070605
    test_ld_rr ld_s, r1, r1, r2, 0, 4, 0x08070605, 0x08070605 - read_buf

    /* ld_s b, [sp, u7] */
    test_ld ld_s, r1, sp, 0, 0, 0x04030201
    test_ld ld_s, r1, sp, 4, 0, 0x08070605
    test_ld ld_s, r1, sp, 32, 0, 0x24232221
    test_ld ld_s, r1, sp, 124, 0, 0x807f7e7d
    test_ld ld_s, r13, sp, 8, 0, 0x0c0b0a09

    /* ld_s c, [b, u7] */
    test_ld ld_s, r13, r12, 0, 0, 0x04030201
    test_ld ld_s, r13, r12, 8, 0, 0x0c0b0a09
    test_ld ld_s, r13, r12, 124, 0, 0x807f7e7d
    test_ld ld_s, r1, r0, 4, 0, 0x08070605
    test_ld ld_s, r0, r0, 4, 0, 0x08070605, 0x08070605 - read_buf

    /* ld_s r0, [gp, s11], gp is read_buf + 128 */
    test_ld ld_s, r0, gp, 0, 128, 0x84838281
    test_ld ld_s, r0, gp, -128, 128, 0x04030201
    test_ld ld_s, r0, gp, -4, 128, 0x807f7e7d
    test_ld ld_s, r0, gp, 124, 128, 0xcafe8000

    /* ld_s b, [pcl, u10]: pcl is the address of the instruction, aligned
     * to 4 bytes. The data is a word after the instruction */
    mov     r1, POISON
    .p2align 2
    ld_s    r1, [pcl, 4]
    b_s     1f
    .word   0xcafe1234
1:  check   r1, 0xcafe1234
    mov     r1, POISON
    .p2align 2
    nop_s
    ld_s    r1, [pcl, 8]
    b_s     1f
    nop_s
    .word   0x600d600d
1:  check   r1, 0x600d600d

    /* ld_s with .as and all the registers is not in all the cores */
#ifdef __ARCHS__
    /* ld_s a, [h, u5], h is r0-r31 */
    test_ld ld_s, r0, r5, 0, 0, 0x04030201
    test_ld ld_s, r1, r5, 4, 0, 0x08070605
    test_ld ld_s, r2, r5, 28, 0, 0x201f1e1d
    test_ld ld_s, r3, r24, 8, 0, 0x0c0b0a09
    test_ld ld_s, r3, gp, 28, 128, 0xa09f9e9d
    /* ld_s.as a, [b, c] */
    test_ld_rr ld_s.as, r0, r1, r2, 0, 0, 0x04030201
    test_ld_rr ld_s.as, r0, r1, r2, 0, 1, 0x08070605
    test_ld_rr ld_s.as, r0, r1, r2, 0, 7, 0x201f1e1d
    test_ld_rr ld_s.as, r3, r13, r12, 0, 4, 0x14131211
    test_ld_rr ld_s.as, r1, r1, r2, 0, 2, 0x0c0b0a09, 0x0c0b0a09 - read_buf
#endif

#ifndef __ARCEM__
    /* ld_s r1, [gp, s11] */
    test_ld ld_s, r1, gp, 32, 128, 0xa4a3a2a1
    test_ld ld_s, r1, gp, 124, 128, 0xcafe8000
    test_ld ld_s, r1, gp, -4, 128, 0x807f7e7d
    test_ld ld_s, r1, gp, -128, 128, 0x04030201
#endif

    /* ldb_s a, [b, c], b, [sp, u7], c, [b, u5], r0, [gp, s9] */
    test_ld_rr ldb_s, r3, r1, r2, 0, 0, 0x01
    test_ld_rr ldb_s, r3, r1, r2, 0, 7, 0x08
    test_ld_rr ldb_s, r3, r1, r2, 0, 127, 0x80
    test_ld ldb_s, r1, sp, 0, 0, 0x01
    test_ld ldb_s, r1, sp, 4, 0, 0x05
    test_ld ldb_s, r1, sp, 124, 0, 0x7d
    test_ld ldb_s, r13, r12, 0, 0, 0x01
    test_ld ldb_s, r13, r12, 1, 0, 0x02
    test_ld ldb_s, r13, r12, 31, 0, 0x20
    test_ld ldb_s, r0, gp, 0, 128, 0x81
    test_ld ldb_s, r0, gp, -1, 128, 0x80
    test_ld ldb_s, r0, gp, -128, 128, 0x01
    test_ld ldb_s, r0, gp, 127, 128, 0xca

    /* ldh_s a, [b, c], c, [b, u6], r0, [gp, s10] and ldh_s.x c, [b, u6] */
    test_ld_rr ldh_s, r3, r1, r2, 0, 0, 0x0201
    test_ld_rr ldh_s, r3, r1, r2, 0, 2, 0x0403
    test_ld_rr ldh_s, r3, r1, r2, 0, 252, 0x8000
    test_ld ldh_s, r13, r12, 0, 0, 0x0201
    test_ld ldh_s, r13, r12, 4, 0, 0x0605
    test_ld ldh_s, r13, r12, 62, 0, 0x403f
    test_ld ldh_s, r0, gp, 0, 128, 0x8281
    test_ld ldh_s, r0, gp, -2, 128, 0x807f
    test_ld ldh_s, r0, gp, -128, 128, 0x0201
    test_ld ldh_s, r0, gp, 124, 128, 0x8000
    test_ld ldh_s.x, r13, r12, 0, 0, 0x0201
    test_ld ldh_s.x, r13, r12, 62, 0, 0x403f
    test_ld ldh_s.x, r13, r12, 62, 192, 0xffffcafe
    test_ld ldh_s.x, r13, r12, 0, 252, 0xffff8000

    test_end

    define_bufs
