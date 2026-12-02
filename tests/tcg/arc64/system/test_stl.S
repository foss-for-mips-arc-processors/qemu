/*
 * STL: 64-bit store
 */

#include "macros64.inc"

    test_begin

    /* stl c, [b, s9] */
    clear_write_buf
    testl_st stl, r1, r2, 0, 0, 0xdeadbeefcafef00d
    checkl_mem ldl, 0, 0xdeadbeefcafef00d
    testl_st stl, r1, r2, 8, 0, 0x1122334455667788
    checkl_mem ldl, 8, 0x1122334455667788
    testl_st stl, r1, r2, -8, 24, 0x8000000000000001
    checkl_mem ldl, 16, 0x8000000000000001
    testl_st stl, r1, r2, 248, 0, 0x7fffffffffffffff
    checkl_mem ldl, 248, 0x7fffffffffffffff
    testl_st stl, r1, r2, -256, 256, 0xfedcba9876543210
    checkl_mem ldl, 0, 0xfedcba9876543210
    testl_st stl, r12, r13, 32, 0, 0xa5a5a5a55a5a5a5a
    checkl_mem ldl, 32, 0xa5a5a5a55a5a5a5a
    /* The data and the base are the same register */
    clear_write_buf
    movl    r1, write_buf
    stl     r1, [r1, 8]
    movl    r21, write_buf + 8
    ldl     r21, [r21]
    checkl_addr r21, write_buf
    stl.ab  r1, [r1, 8]
    movl    r21, write_buf
    ldl     r21, [r21]
    checkl_addr r21, write_buf
    checkl_addr r1, write_buf + 8
    /* The neighbours are not changed */
    clear_write_buf
    testl_st stl, r1, r2, 16, 0, 0xffffffffffffffff
    checkl_mem ldl, 8, 0
    checkl_mem ldl, 16, 0xffffffffffffffff
    checkl_mem ldl, 24, 0

    /* .a: the base is updated before the store */
    clear_write_buf
    testl_st stl.a, r1, r2, 40, 0, 0x0102030405060708, 40
    checkl_mem ldl, 40, 0x0102030405060708
    testl_st stl.a, r1, r2, -8, 64, 0x1112131415161718, 56
    checkl_mem ldl, 56, 0x1112131415161718

    /* .ab: the base is updated after the store */
    clear_write_buf
    testl_st stl.ab, r1, r2, 8, 0, 0x2122232425262728, 8
    checkl_mem ldl, 0, 0x2122232425262728
    testl_st stl.ab, r1, r2, -8, 72, 0x3132333435363738, 64
    checkl_mem ldl, 72, 0x3132333435363738

    /* .as: the offset is scaled by 8 and the base is not changed */
    clear_write_buf
    testl_st stl.as, r1, r2, 1, 0, 0x4142434445464748
    checkl_mem ldl, 8, 0x4142434445464748
    testl_st stl.as, r1, r2, 31, 0, 0x5152535455565758
    checkl_mem ldl, 248, 0x5152535455565758
    testl_st stl.as, r1, r2, -2, 32, 0x6162636465666768
    checkl_mem ldl, 16, 0x6162636465666768

    /* stl w6, [b, s9]: w6 is sign-extended to 64 bits */
    clear_write_buf
    testl_st_i stl, 0, r2, 0, 0
    checkl_mem ldl, 0, 0
    testl_st_i stl, 5, r2, 8, 0
    checkl_mem ldl, 8, 5
    testl_st_i stl, 31, r2, 16, 0
    checkl_mem ldl, 16, 31
    testl_st_i stl, -1, r2, 24, 0
    checkl_mem ldl, 24, 0xffffffffffffffff
    testl_st_i stl, -32, r2, 32, 0
    checkl_mem ldl, 32, 0xffffffffffffffe0
    testl_st_i stl, -10, r2, 40, 0
    checkl_mem ldl, 40, 0xfffffffffffffff6
    clear_write_buf
    testl_st_i stl.a, 7, r2, 48, 0, 48
    checkl_mem ldl, 48, 7
    testl_st_i stl.ab, -7, r2, 8, 56, 64
    checkl_mem ldl, 56, 0xfffffffffffffff9
    testl_st_i stl.as, 13, r2, 9, 0
    checkl_mem ldl, 72, 13
    testl_st_i stl.as, -3, r2, 10, 0
    checkl_mem ldl, 80, 0xfffffffffffffffd

    /* stl limm, [b, s9] */
    clear_write_buf
    testl_st_i stl, 0x12345678, r2, 0, 0
    checkl_mem ldl, 0, 0x12345678
    testl_st_i stl, 0x7fffffff, r2, 8, 0
    checkl_mem ldl, 8, 0x7fffffff
    testl_st_i stl, -100, r2, 16, 0
    checkl_mem ldl, 16, 0xffffffffffffff9c
    testl_st_i stl, -0x80000000, r2, 24, 0
    checkl_mem ldl, 24, 0xffffffff80000000
    testl_st_i stl, 0x80000000, r2, 32, 0
    checkl_mem ldl, 32, 0x80000000
    testl_st_i stl, 0xffffffff, r2, 40, 0
    checkl_mem ldl, 40, 0xffffffff
    testl_st_i stl, 0xcafebabe, r2, 48, 0
    checkl_mem ldl, 48, 0xcafebabe
    testl_st_i stl.a, 0xcafebabe, r2, 56, 0, 56
    checkl_mem ldl, 56, 0xcafebabe
    testl_st_i stl.ab, -100, r2, 8, 64, 72
    checkl_mem ldl, 64, 0xffffffffffffff9c
    testl_st_i stl.as, 0x12345678, r2, 10, 0
    checkl_mem ldl, 80, 0x12345678

    /* Unaligned accesses, STATUS32.AD is set by crt0 */
    clear_write_buf
    testl_st stl, r1, r2, 1, 0, 0x0102030405060708
    checkl_mem ldb, 1, 0x08
    checkl_mem ldb, 8, 0x01
    checkl_mem ldl, 0, 0x0203040506070800
    checkl_mem ldl, 8, 0x01
    testl_st stl.ab, r1, r2, 5, 25, 0x1112131415161718, 30
    checkl_mem ldb, 25, 0x18
    checkl_mem ldb, 32, 0x11
    testl_st_i stl, -1, r2, 43, 0
    checkl_mem ldb, 43, 0xff
    checkl_mem ldb, 50, 0xff
    checkl_mem ldb, 42, 0
    checkl_mem ldb, 51, 0

    test_end

    define_bufs
