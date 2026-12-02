/*
 * ST, STB, STH and ST_S, STB_S, STH_S: stores
 */

#include "macros.inc"

    test_begin

    /* st c, [b, s9] */
    clear_write_buf
    test_st st, r1, r2, 0, 0, 0xcafebabe
    check_mem ld, 0, 0xcafebabe
    test_st st, r1, r2, 4, 0, 0x12345678
    check_mem ld, 4, 0x12345678
    test_st st, r1, r2, -8, 16, 0xdeadbeef
    check_mem ld, 8, 0xdeadbeef
    test_st st, r1, r2, 252, 0, 0x55aa55aa
    check_mem ld, 252, 0x55aa55aa
    test_st st, r1, r2, -256, 256, 0x01020304
    check_mem ld, 0, 0x01020304
    test_st st, r12, r13, 16, 0, 0xa5a5a5a5
    check_mem ld, 16, 0xa5a5a5a5
    /* The data and the base are the same register */
    clear_write_buf
    mov     r1, write_buf
    st      r1, [r1, 8]
    check_mem ld, 8, write_buf
    st.ab   r1, [r1, 4]
    check_mem ld, 0, write_buf
    check   r1, write_buf + 4
    /* The neighbours are not changed */
    clear_write_buf
    test_st st, r1, r2, 8, 0, 0xffffffff
    check_mem ld, 4, 0
    check_mem ld, 8, 0xffffffff
    check_mem ld, 12, 0

    /* stb, sth */
    clear_write_buf
    test_st stb, r1, r2, 16, 0, 0xaabbcc11
    check_mem ld, 16, 0x11
    test_st stb, r1, r2, 33, 0, 0xaabbcc22
    check_mem ld, 32, 0x2200
    test_st stb, r1, r2, 34, 0, 0xff
    check_mem ld, 32, 0xff2200
    test_st stb, r1, r2, 35, 0, 0x80
    check_mem ld, 32, 0x80ff2200
    test_st sth, r1, r2, 20, 0, 0xaabb1234
    check_mem ld, 20, 0x1234
    test_st sth, r1, r2, 26, 0, 0xbeef
    check_mem ld, 24, 0xbeef0000
    test_st sth, r1, r2, -4, 68, 0x8000
    check_mem ld, 64, 0x8000

    /* .di */
    clear_write_buf
    test_st st.di, r1, r2, 48, 0, 0xfeed0004
    check_mem ld, 48, 0xfeed0004
    test_st stb.di, r1, r2, 52, 0, 0x5a
    check_mem ld, 52, 0x5a
    test_st sth.di, r1, r2, 56, 0, 0x5aa5
    check_mem ld, 56, 0x5aa5

    /* .a: the base is updated before the store */
    clear_write_buf
    test_st st.a, r1, r2, 28, 0, 0xfeed0001, 28
    check_mem ld, 28, 0xfeed0001
    test_st st.a, r1, r2, -8, 44, 0xfeed0002, 36
    check_mem ld, 36, 0xfeed0002
    test_st stb.a, r1, r2, 61, 0, 0x7f, 61
    check_mem ld, 60, 0x7f00
    test_st sth.a, r1, r2, 66, 0, 0x1357, 66
    check_mem ld, 64, 0x13570000

    /* .ab: the base is updated after the store */
    clear_write_buf
    test_st st.ab, r1, r2, 32, 0, 0xfeed0003, 32
    check_mem ld, 0, 0xfeed0003
    test_st st.ab, r1, r2, -4, 68, 0xfeed0004, 64
    check_mem ld, 68, 0xfeed0004
    test_st stb.ab, r1, r2, 3, 41, 0x6e, 44
    check_mem ld, 40, 0x6e00
    test_st sth.ab, r1, r2, 4, 82, 0x2468, 86
    check_mem ld, 80, 0x24680000

    /* .as: the offset is scaled and the base is not changed */
    clear_write_buf
    test_st st.as, r1, r2, 9, 0, 0xfeed0005
    check_mem ld, 36, 0xfeed0005
    test_st st.as, r1, r2, -2, 16, 0xfeed0006
    check_mem ld, 8, 0xfeed0006
    test_st sth.as, r1, r2, 21, 0, 0xaabb1234
    check_mem ld, 40, 0x12340000
    test_st sth.as, r1, r2, 22, 0, 0x4321
    check_mem ld, 44, 0x4321

    /* st w6, [b, s9]: w6 is sign-extended */
    clear_write_buf
    test_st_i st, 0, r2, 0, 0
    check_mem ld, 0, 0
    test_st_i st, 5, r2, 8, 0
    check_mem ld, 8, 5
    test_st_i st, 31, r2, 4, 0
    check_mem ld, 4, 31
    test_st_i st, -1, r2, 12, 0
    check_mem ld, 12, 0xffffffff
    test_st_i st, -32, r2, 16, 0
    check_mem ld, 16, 0xffffffe0
    test_st_i st, -10, r2, 20, 0
    check_mem ld, 20, 0xfffffff6
    test_st_i stb, 0x05, r2, 24, 0
    check_mem ld, 24, 0x05
    test_st_i stb, -1, r2, 26, 0
    check_mem ld, 24, 0xff0005
    test_st_i sth, 0x1f, r2, 28, 0
    check_mem ld, 28, 0x1f
    test_st_i sth, -1, r2, 30, 0
    check_mem ld, 28, 0xffff001f
    clear_write_buf
    test_st_i st.a, 7, r2, 32, 0, 32
    check_mem ld, 32, 7
    test_st_i st.ab, -7, r2, 4, 36, 40
    check_mem ld, 36, 0xfffffff9
    test_st_i st.as, 13, r2, 11, 0
    check_mem ld, 44, 13
    test_st_i st.di, -3, r2, 48, 0
    check_mem ld, 48, 0xfffffffd
    test_st_i stb.a, 9, r2, 53, 0, 53
    check_mem ld, 52, 0x900
    test_st_i sth.ab, -2, r2, 2, 56, 58
    check_mem ld, 56, 0xfffe

/* Unaligned accesses, STATUS32.AD is set by crt0. ARC EM does not have them */
#ifndef __ARCEM__
    clear_write_buf
    test_st st, r1, r2, 1, 0, 0x11223344
    check_mem ldb, 1, 0x44
    check_mem ldb, 4, 0x11
    check_mem ld, 0, 0x22334400
    check_mem ld, 4, 0x11
    test_st st, r1, r2, 3, 16, 0xaabbccdd
    check_mem ld, 19, 0xaabbccdd
    test_st sth, r1, r2, 1, 32, 0x9876
    check_mem ld, 32, 0x00987600
    test_st st.ab, r1, r2, 5, 41, 0x55667788, 46
    check_mem ld, 41, 0x55667788
#endif

    /* st_s c, [b, u7]: the registers are r0-r3 and r12-r15 */
    clear_write_buf
    test_st st_s, r1, r2, 0, 0, 0xcafebabe
    check_mem ld, 0, 0xcafebabe
    test_st st_s, r13, r12, 8, 0, 0x12345678
    check_mem ld, 8, 0x12345678
    test_st st_s, r3, r0, 124, 0, 0xdeadbeef
    check_mem ld, 124, 0xdeadbeef

    /* st_s b, [sp, u7], sp is write_buf */
    test_st st_s, r1, sp, 16, 0, 0xa1b2c3d4
    check_mem ld, 16, 0xa1b2c3d4
    test_st st_s, r13, sp, 20, 0, 0x55aa55aa
    check_mem ld, 20, 0x55aa55aa
    test_st st_s, r1, sp, 124, 0, 0xfeedface
    check_mem ld, 124, 0xfeedface

#ifndef __ARCEM__
    /* st_s r0, [gp, s11], gp is write_buf + 128 */
    clear_write_buf
    test_st st_s, r0, gp, 0, 128, 0xcafebabe
    check_mem ld, 128, 0xcafebabe
    test_st st_s, r0, gp, 4, 128, 0xdeadbeef
    check_mem ld, 132, 0xdeadbeef
    test_st st_s, r0, gp, -4, 128, 0x12345678
    check_mem ld, 124, 0x12345678
    test_st st_s, r0, gp, -128, 128, 0xa1b2c3d4
    check_mem ld, 0, 0xa1b2c3d4
    test_st st_s, r0, gp, 124, 128, 0xfeedface
    check_mem ld, 252, 0xfeedface
#endif

    /* stb_s b, [sp, u7], c, [b, u5] */
    clear_write_buf
    test_st stb_s, r1, sp, 32, 0, 0xaabbcc12
    check_mem ld, 32, 0x12
    test_st stb_s, r1, sp, 124, 0, 0xa5
    check_mem ld, 124, 0xa5
    test_st stb_s, r1, r13, 0, 32, 0xa5
    check_mem ld, 32, 0xa5
    test_st stb_s, r1, r13, 5, 32, 0xc7
    check_mem ld, 36, 0xc700
    test_st stb_s, r1, r13, 31, 64, 0xde
    check_mem ld, 92, 0xde000000
    test_st stb_s, r1, r13, 0, 40, 0xaabbcc12
    check_mem ld, 40, 0x12

    /* sth_s c, [b, u6] */
    test_st sth_s, r1, r13, 0, 96, 0x0000abcd
    check_mem ld, 96, 0xabcd
    test_st sth_s, r1, r13, 2, 96, 0x00001234
    check_mem ld, 96, 0x1234abcd
    test_st sth_s, r1, r13, 62, 0, 0x00005678
    check_mem ld, 60, 0x56780000
    test_st sth_s, r1, r13, 0, 104, 0xaabbc1d2
    check_mem ld, 104, 0xc1d2

    test_end

    define_bufs
