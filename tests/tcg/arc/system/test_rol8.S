/*
 * ROL8: a = b rotated left by 8
 */

#include "macros.inc"

    test_begin

    /* rol8 b, c */
    test_rr rol8, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr rol8, r0, r1, 1, F_ZNCV, 0x100, F_ZNCV
    test_rr rol8, r0, r1, 0xff, F_ZNCV, 0xff00, F_ZNCV
    test_rr rol8, r0, r1, 0xff000000, F_ZNCV, 0xff, F_ZNCV
    test_rr rol8, r0, r1, 0x12345678, F_ZNCV, 0x34567812, F_ZNCV
    test_rr rol8, r0, r1, 0xcafebabe, F_ZNCV, 0xfebabeca, F_ZNCV
    test_rr rol8, r0, r1, 0xdeadbeef, F_ZNCV, 0xadbeefde, F_ZNCV
    test_rr rol8, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr rol8, r0, r1, 0x55555555, F_ZNCV, 0x55555555, F_ZNCV
    test_rr rol8, r0, r1, 0xaabbccdd, F_ZNCV, 0xbbccddaa, F_ZNCV
    test_rr rol8, r1, r1, 0xdeadbeef, F_ZNCV, 0xadbeefde, F_ZNCV
    test_rr rol8, r1, r1, 0x80000000, F_ZNCV, 0x80, F_ZNCV

    /* rol8 b, u6 */
    test_ri rol8, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri rol8, r0, 1, F_ZNCV, 0x100, F_ZNCV
    test_ri rol8, r0, 63, F_ZNCV, 0x3f00, F_ZNCV

    /* rol8 b, limm */
    test_ri rol8, r0, 0xcafebabe, F_ZNCV, 0xfebabeca, F_ZNCV
    test_ri rol8, r0, 0x12345678, F_ZNCV, 0x34567812, F_ZNCV
    test_ri rol8, r0, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV

    /* rol8.f */
    test_rr rol8.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr rol8.f, r0, r1, 1, F_ZNCV, 0x100, F_C | F_V
    test_rr rol8.f, r0, r1, 0x12345678, F_ZNCV, 0x34567812, F_C | F_V
    test_rr rol8.f, r0, r1, 0x00800000, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr rol8.f, r0, r1, 0xdeadbeef, F_ZNCV, 0xadbeefde, F_N | F_C | F_V
    test_rr rol8.f, r0, r1, 0xdeadbeef, 0, 0xadbeefde, F_N
    test_ri rol8.f, r0, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_ri rol8.f, r0, 63, F_ZNCV, 0x3f00, F_C | F_V

    test_end
