/*
 * LD, LDB, LDH, ST, STB, STH and their 16-bit forms with 64-bit values
 *
 * On ARC64 the loads of a word, a byte and a halfword clear the upper 32
 * bits of the destination, and the .x forms sign-extend the data to
 * bit 63. A store writes only the low 32, 8 or 16 bits of a register, and
 * the upper bits of the register do not matter.
 */

#include "macros64.inc"

    test_begin

    /* ld, ldb, ldh: the upper bits of the destination are cleared */
    testl_ld ld, r1, r2, 0, 0, 0x04030201
    testl_ld ld, r1, r2, 248, 0, 0xfcfbfaf9
    testl_ld ld, r1, r2, 252, 0, 0xcafe8000
    testl_ld ld, r12, r13, 252, 0, 0xcafe8000
    testl_ld ldb, r1, r2, 127, 0, 0x80
    testl_ld ldb, r1, r2, 255, 0, 0xca
    testl_ld ldh, r1, r2, 252, 0, 0x8000
    testl_ld ldh, r1, r2, 254, 0, 0xcafe
    testl_ld ld.di, r1, r2, 252, 0, 0xcafe8000
    testl_ld ldb.di, r1, r2, 253, 0, 0x80
    testl_ld ldh.di, r1, r2, 254, 0, 0xcafe

    /* ld.x: the word is sign-extended to 64 bits */
    testl_ld ld.x, r1, r2, 0, 0, 0x04030201
    testl_ld ld.x, r1, r2, 248, 0, 0xfffffffffcfbfaf9
    testl_ld ld.x, r1, r2, 252, 0, 0xffffffffcafe8000
    testl_ld ld.x.a, r1, r2, 252, 0, 0xffffffffcafe8000, 252
    testl_ld ld.x.ab, r1, r2, 4, 252, 0xffffffffcafe8000, 256
    testl_ld ld.x.as, r1, r2, 63, 0, 0xffffffffcafe8000

    /* ldb.x, ldh.x: sign-extended to 64 bits */
    testl_ld ldb.x, r1, r2, 0, 0, 0x01
    testl_ld ldb.x, r1, r2, 127, 0, 0xffffffffffffff80
    testl_ld ldb.x, r1, r2, 255, 0, 0xffffffffffffffca
    testl_ld ldh.x, r1, r2, 0, 0, 0x0201
    testl_ld ldh.x, r1, r2, 252, 0, 0xffffffffffff8000
    testl_ld ldh.x, r1, r2, 254, 0, 0xffffffffffffcafe
    testl_ld ldb.x.a, r1, r2, 127, 0, 0xffffffffffffff80, 127
    testl_ld ldb.x.ab, r1, r2, 3, 127, 0xffffffffffffff80, 130
    testl_ld ldh.x.a, r1, r2, 252, 0, 0xffffffffffff8000, 252
    testl_ld ldh.x.ab, r1, r2, 2, 252, 0xffffffffffff8000, 254
    testl_ld ldh.x.as, r1, r2, 127, 0, 0xffffffffffffcafe
    testl_ld ldh.x.as, r1, r2, 126, 0, 0xffffffffffff8000
    testl_ld ldh.x.di, r1, r2, 254, 0, 0xffffffffffffcafe
    testl_ld ldb.x.di, r1, r2, 253, 0, 0xffffffffffffff80

    /* The destination was not zero before: the upper bits are cleared */
    testl_ld ld.a, r1, r2, 252, 0, 0xcafe8000, 252
    testl_ld ld.ab, r1, r2, 4, 252, 0xcafe8000, 256
    testl_ld ldb.a, r1, r2, 253, 0, 0x80, 253
    testl_ld ldh.ab, r1, r2, 2, 252, 0x8000, 254
    testl_ld ld.as, r1, r2, 63, 0, 0xcafe8000
    testl_ld ldh.as, r1, r2, 127, 0, 0xcafe
    testl_ld_rr ld, r1, r2, r3, 0, 252, 0xcafe8000
    testl_ld_rr ld.x, r1, r2, r3, 0, 252, 0xffffffffcafe8000
    testl_ld_rr ldb.x, r1, r2, r3, 0, 127, 0xffffffffffffff80
    testl_ld_rr ldh, r1, r2, r3, 0, 254, 0xcafe
    testl_ld_rr ldh.x, r1, r2, r3, 0, 254, 0xffffffffffffcafe
    testl_ld_rr ld, r1, r2, r3, 16, -16, 0x04030201
    testl_ld_rr ld.x.a, r1, r2, r3, 0, 252, 0xffffffffcafe8000, 252
    testl_ld_rr ld.ab, r1, r2, r3, 0, 8, 0x04030201, 8
    testl_ld_rr ld.as, r1, r2, r3, 0, 63, 0xcafe8000
    testl_ld_rr ldh.x.as, r1, r2, r3, 0, 126, 0xffffffffffff8000

    /* ld_s, ldb_s, ldh_s, ldh_s.x */
    testl_ld ld_s, r1, sp, 124, 0, 0x807f7e7d
    testl_ld ld_s, r13, r12, 124, 0, 0x807f7e7d
    testl_ld ld_s, r0, gp, 124, 128, 0xcafe8000
    testl_ld_rr ld_s, r3, r1, r2, 0, 124, 0x807f7e7d
    testl_ld ldb_s, r13, r12, 31, 0, 0x20
    testl_ld ldb_s, r0, gp, 127, 128, 0xca
    testl_ld ldh_s, r0, gp, 124, 128, 0x8000
    testl_ld ldh_s, r13, r12, 62, 0, 0x403f
    testl_ld ldh_s.x, r13, r12, 62, 0, 0x403f
    testl_ld ldh_s.x, r13, r12, 0, 252, 0xffffffffffff8000
    testl_ld ldh_s.x, r13, r12, 2, 252, 0xffffffffffffcafe

    /* st: only the low 32 bits of the register are stored */
    clear_write_buf
    testl_st st, r1, r2, 0, 0, 0xdeadbeef12345678
    checkl_mem ldl, 0, 0x12345678
    testl_st st, r1, r2, 8, 0, 0xffffffffffffffff
    checkl_mem ldl, 8, 0xffffffff
    testl_st st, r1, r2, 16, 0, 0x8000000100000002
    checkl_mem ldl, 16, 0x00000002
    testl_st st, r12, r13, 24, 0, 0xabcdef0123456789
    checkl_mem ldl, 24, 0x23456789
    testl_st st.a, r1, r2, 32, 0, 0x1111111122222222, 32
    checkl_mem ldl, 32, 0x22222222
    testl_st st.ab, r1, r2, 8, 40, 0x3333333344444444, 48
    checkl_mem ldl, 40, 0x44444444
    testl_st st.as, r1, r2, 14, 0, 0x5555555566666666
    checkl_mem ldl, 56, 0x66666666
    testl_st st.di, r1, r2, 64, 0, 0x7777777788888888
    checkl_mem ldl, 64, 0x88888888

    /* stb, sth: only the low 8 and 16 bits are stored */
    clear_write_buf
    testl_st stb, r1, r2, 0, 0, 0xdeadbeef123456aa
    checkl_mem ldl, 0, 0xaa
    testl_st stb, r1, r2, 9, 0, 0xffffffffffffff80
    checkl_mem ldl, 8, 0x8000
    testl_st sth, r1, r2, 16, 0, 0xdeadbeef1234abcd
    checkl_mem ldl, 16, 0xabcd
    testl_st sth, r1, r2, 26, 0, 0xffffffffffff8001
    checkl_mem ldl, 24, 0x80010000
    testl_st stb.a, r1, r2, 33, 0, 0x1234567890abcd0e, 33
    checkl_mem ldl, 32, 0x0e00
    testl_st sth.ab, r1, r2, 2, 40, 0x1234567890abcdef, 42
    checkl_mem ldl, 40, 0xcdef
    testl_st sth.as, r1, r2, 25, 0, 0xfedcba0987654321
    checkl_mem ldl, 48, 0x43210000

    /* st w6 and st limm: the data is a 32-bit value */
    clear_write_buf
    testl_st_i st, -1, r2, 0, 0
    checkl_mem ldl, 0, 0xffffffff
    testl_st_i st, 5, r2, 8, 0
    checkl_mem ldl, 8, 5
    testl_st_i st, 0x12345678, r2, 16, 0
    checkl_mem ldl, 16, 0x12345678
    testl_st_i st, 0xcafebabe, r2, 24, 0
    checkl_mem ldl, 24, 0xcafebabe
    testl_st_i stb, -1, r2, 32, 0
    checkl_mem ldl, 32, 0xff
    testl_st_i sth, -1, r2, 40, 0
    checkl_mem ldl, 40, 0xffff
    testl_st_i st.ab, -7, r2, 4, 48, 52
    checkl_mem ldl, 48, 0xfffffff9

    /* st_s, stb_s, sth_s */
    clear_write_buf
    testl_st st_s, r1, sp, 16, 0, 0xdeadbeef12345678
    checkl_mem ldl, 16, 0x12345678
    testl_st st_s, r13, r12, 8, 0, 0xffffffff87654321
    checkl_mem ldl, 8, 0x87654321
    testl_st st_s, r0, gp, 0, 128, 0xaaaaaaaa55555555
    checkl_mem ldl, 128, 0x55555555
    testl_st stb_s, r1, sp, 32, 0, 0xdeadbeef123456aa
    checkl_mem ldl, 32, 0xaa
    testl_st stb_s, r1, r13, 5, 40, 0xffffffffffffff80
    checkl_mem ldl, 40, 0x800000000000
    testl_st sth_s, r1, r13, 2, 48, 0xdeadbeef1234abcd
    checkl_mem ldl, 48, 0xabcd0000

    test_end

    define_bufs
