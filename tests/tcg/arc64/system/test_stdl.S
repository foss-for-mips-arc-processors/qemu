/*
 * STDL: 128-bit store of a pair of 64-bit registers
 *
 * STDL s, [b, off] stores mem[ea] = s and mem[ea+8] = s+1, s is even. A
 * w6 constant or a LIMM is one 64-bit value, it is stored in both halves
 * (a w6 and a signed LIMM are sign-extended, an unsigned LIMM is
 * zero-extended). .a updates the base before the store, .ab after the
 * store, and .as scales the offset by 8. STDL has no .di.
 */

#include "macros64.inc"

    test_begin

    /* stdl c, [b, s9] */
    clear_write_buf
    testl_std stdl, r4, r5, r2, 0, 0, 0x1111222233334444, 0x5555666677778888
    checkl_mem ldl, 0, 0x1111222233334444
    checkl_mem ldl, 8, 0x5555666677778888
    testl_std stdl, r4, r5, r2, 16, 0, 0x8000000000000001, 0x7fffffffffffffff
    checkl_mem ldl, 16, 0x8000000000000001
    checkl_mem ldl, 24, 0x7fffffffffffffff
    testl_std stdl, r4, r5, r2, -16, 48, 0xa5a5a5a55a5a5a5a, 0xfedcba9876543210
    checkl_mem ldl, 32, 0xa5a5a5a55a5a5a5a
    checkl_mem ldl, 40, 0xfedcba9876543210
    testl_std stdl, r4, r5, r2, 240, 0, 0x0102030405060708, 0x090a0b0c0d0e0f10
    checkl_mem ldl, 240, 0x0102030405060708
    checkl_mem ldl, 248, 0x090a0b0c0d0e0f10
    testl_std stdl, r0, r1, r2, -256, 256, 0xc0c0c0c0c0c0c0c0, 0xd0d0d0d0d0d0d0d0
    checkl_mem ldl, 0, 0xc0c0c0c0c0c0c0c0
    checkl_mem ldl, 8, 0xd0d0d0d0d0d0d0d0
    testl_std stdl, r12, r13, r14, 64, 0, 0xe0e0e0e0e0e0e0e0, 0xf0f0f0f0f0f0f0f0
    checkl_mem ldl, 64, 0xe0e0e0e0e0e0e0e0
    checkl_mem ldl, 72, 0xf0f0f0f0f0f0f0f0
    /* The neighbours are not changed */
    clear_write_buf
    testl_std stdl, r4, r5, r2, 32, 0, 0xffffffffffffffff, 0xffffffffffffffff
    checkl_mem ldl, 24, 0
    checkl_mem ldl, 32, 0xffffffffffffffff
    checkl_mem ldl, 40, 0xffffffffffffffff
    checkl_mem ldl, 48, 0

    /* .a: the base is updated before the store */
    clear_write_buf
    testl_std stdl.a, r4, r5, r2, 16, 0, 0x2121212121212121, 0x2222222222222222, 16
    checkl_mem ldl, 16, 0x2121212121212121
    checkl_mem ldl, 24, 0x2222222222222222
    testl_std stdl.a, r4, r5, r2, -16, 64, 0x3131313131313131, 0x3232323232323232, 48
    checkl_mem ldl, 48, 0x3131313131313131
    checkl_mem ldl, 56, 0x3232323232323232

    /* .ab: the base is updated after the store */
    clear_write_buf
    testl_std stdl.ab, r4, r5, r2, 16, 0, 0x4141414141414141, 0x4242424242424242, 16
    checkl_mem ldl, 0, 0x4141414141414141
    checkl_mem ldl, 8, 0x4242424242424242
    testl_std stdl.ab, r4, r5, r2, -16, 80, 0x5151515151515151, 0x5252525252525252, 64
    checkl_mem ldl, 80, 0x5151515151515151
    checkl_mem ldl, 88, 0x5252525252525252

    /* .as: the offset is scaled by 8 and the base is not changed */
    clear_write_buf
    testl_std stdl.as, r4, r5, r2, 2, 0, 0x6161616161616161, 0x6262626262626262
    checkl_mem ldl, 16, 0x6161616161616161
    checkl_mem ldl, 24, 0x6262626262626262
    testl_std stdl.as, r4, r5, r2, 30, 0, 0x7171717171717171, 0x7272727272727272
    checkl_mem ldl, 240, 0x7171717171717171
    checkl_mem ldl, 248, 0x7272727272727272
    testl_std stdl.as, r4, r5, r2, -2, 64, 0x8181818181818181, 0x8282828282828282
    checkl_mem ldl, 48, 0x8181818181818181
    checkl_mem ldl, 56, 0x8282828282828282

    /* stdl w6, [b, s9]: the constant is stored in both halves */
    clear_write_buf
    testl_st_i stdl, 5, r2, 0, 0
    checkl_mem ldl, 0, 5
    checkl_mem ldl, 8, 5
    testl_st_i stdl, 31, r2, 16, 0
    checkl_mem ldl, 16, 31
    checkl_mem ldl, 24, 31
    testl_st_i stdl, -1, r2, 32, 0
    checkl_mem ldl, 32, 0xffffffffffffffff
    checkl_mem ldl, 40, 0xffffffffffffffff
    testl_st_i stdl, -32, r2, 48, 0
    checkl_mem ldl, 48, 0xffffffffffffffe0
    checkl_mem ldl, 56, 0xffffffffffffffe0
    testl_st_i stdl.a, 7, r2, 64, 0, 64
    checkl_mem ldl, 64, 7
    checkl_mem ldl, 72, 7
    testl_st_i stdl.ab, -7, r2, 16, 80, 96
    checkl_mem ldl, 80, 0xfffffffffffffff9
    checkl_mem ldl, 88, 0xfffffffffffffff9
    testl_st_i stdl.as, 13, r2, 14, 0
    checkl_mem ldl, 112, 13
    checkl_mem ldl, 120, 13

    /* stdl limm, [b, s9] */
    clear_write_buf
    testl_st_i stdl, 0x12345678, r2, 0, 0
    checkl_mem ldl, 0, 0x12345678
    checkl_mem ldl, 8, 0x12345678
    testl_st_i stdl, -100, r2, 16, 0
    checkl_mem ldl, 16, 0xffffffffffffff9c
    checkl_mem ldl, 24, 0xffffffffffffff9c
    testl_st_i stdl, 0x80000000, r2, 32, 0
    checkl_mem ldl, 32, 0x80000000
    checkl_mem ldl, 40, 0x80000000
    testl_st_i stdl, 0xcafebabe, r2, 48, 0
    checkl_mem ldl, 48, 0xcafebabe
    checkl_mem ldl, 56, 0xcafebabe
    testl_st_i stdl.a, 0xdeadbeef, r2, 64, 0, 64
    checkl_mem ldl, 64, 0xdeadbeef
    checkl_mem ldl, 72, 0xdeadbeef

    /* The pair and the base: the stored value is the value before the store */
    clear_write_buf
    movl    r2, write_buf
    li64    r3, 0xaa55aa55aa55aa55
    stdl    r2, [r2, 0]
    movl    r21, write_buf
    ldl     r21, [r21]
    checkl_addr r21, write_buf
    checkl_mem ldl, 8, 0xaa55aa55aa55aa55
    clear_write_buf
    li64    r2, 0x1234000000000001
    movl    r3, write_buf
    stdl    r2, [r3, 16]
    checkl_mem ldl, 16, 0x1234000000000001
    movl    r21, write_buf + 24
    ldl     r21, [r21]
    checkl_addr r21, write_buf
    clear_write_buf
    movl    r2, write_buf
    li64    r3, 0xc0dec0dec0dec0de
    stdl.ab r2, [r2, 16]
    movl    r21, write_buf
    ldl     r21, [r21]
    checkl_addr r21, write_buf
    checkl_mem ldl, 8, 0xc0dec0dec0dec0de
    checkl_addr r2, write_buf + 16

    /* Addresses that are not 16-byte aligned, STATUS32.AD is set by crt0 */
    clear_write_buf
    testl_std stdl, r4, r5, r2, 8, 0, 0x0102030405060708, 0x1112131415161718
    checkl_mem ldl, 8, 0x0102030405060708
    checkl_mem ldl, 16, 0x1112131415161718
    testl_std stdl, r4, r5, r2, 1, 32, 0x2122232425262728, 0x3132333435363738
    checkl_mem ldb, 33, 0x28
    checkl_mem ldb, 48, 0x31
    checkl_mem ldb, 32, 0
    checkl_mem ldb, 49, 0

    test_end

    define_bufs
