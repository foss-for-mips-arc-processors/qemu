/*
 * BMSK and BMSK_S: a = b & ((2 << (c & 31)) - 1)
 */

#include "macros.inc"

    test_begin

    /* bmsk a, b, c */
    test_rrr bmsk, r0, r1, r2, 0xffffffff, 0, F_ZNCV, 1, F_ZNCV
    test_rrr bmsk, r0, r1, r2, 0xffffffff, 7, F_ZNCV, 0xff, F_ZNCV
    test_rrr bmsk, r0, r1, r2, 0xffffffff, 15, F_ZNCV, 0xffff, F_ZNCV
    test_rrr bmsk, r0, r1, r2, 0xffffffff, 30, F_ZNCV, 0x7fffffff, F_ZNCV
    test_rrr bmsk, r0, r1, r2, 0xcafebabe, 31, F_ZNCV, 0xcafebabe, F_ZNCV
    test_rrr bmsk, r0, r1, r2, 0x80000000, 31, F_ZNCV, 0x80000000, F_ZNCV
    test_rrr bmsk, r0, r1, r2, 0xffffffff, 32, F_ZNCV, 1, F_ZNCV
    test_rrr bmsk, r0, r1, r2, 0xcafebabe, 63, F_ZNCV, 0xcafebabe, F_ZNCV
    test_rrr bmsk, r0, r1, r2, 0xffffffff, 0xffffff03, F_ZNCV, 0xf, F_ZNCV
    test_rrr bmsk, r1, r1, r1, 0xffffffff, 0xffffffff, F_ZNCV, \
             0xffffffff, F_ZNCV
    test_rrr bmsk, r1, r1, r1, 0x12345678, 0x12345678, F_ZNCV, \
             0x00345678, F_ZNCV

    /* bmsk a, b, u6 */
    test_rri bmsk, r0, r1, 4, 0xffffffff, F_ZNCV, 0x1f, F_ZNCV
    test_rri bmsk, r0, r1, 31, 0xcafebabe, F_ZNCV, 0xcafebabe, F_ZNCV
    test_rri bmsk, r0, r1, 32, 0xffffffff, F_ZNCV, 1, F_ZNCV
    test_rri bmsk, r0, r1, 63, 0xcafebabe, F_ZNCV, 0xcafebabe, F_ZNCV

    /* bmsk b, b, s12 */
    test_rri bmsk, r1, r1, -1, 0xcafebabe, F_ZNCV, 0xcafebabe, F_ZNCV
    test_rri bmsk, r1, r1, -2048, 0xffffffff, F_ZNCV, 1, F_ZNCV
    test_rri bmsk, r1, r1, 2047, 0xcafebabe, F_ZNCV, 0xcafebabe, F_ZNCV

    /* bmsk a, b, limm and bmsk a, limm, c */
    test_rri bmsk, r0, r1, 0x12345678, 0xffffffff, F_ZNCV, 0x01ffffff, F_ZNCV
    test_rir bmsk, r0, 0xcafebabe, r2, 7, F_ZNCV, 0xbe, F_ZNCV

    /* bmsk.f */
    test_rri bmsk.f, r0, r1, 7, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri bmsk.f, r0, r1, 7, 0x12345600, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri bmsk.f, r0, r1, 7, 0x12345678, F_ZNCV, 0x78, F_C | F_V
    test_rri bmsk.f, r0, r1, 31, 0x80000000, F_ZNCV, 0x80000000, \
             F_N | F_C | F_V
    test_rri bmsk.f, r0, r1, 30, 0xffffffff, F_ZNCV, 0x7fffffff, F_C | F_V
    test_rri bmsk.f, r0, r1, 31, 0x7fffffff, F_ZNCV, 0x7fffffff, F_C | F_V
    test_rri bmsk.f, r0, r1, 31, 0x80000000, 0, 0x80000000, F_N

    /* bmsk.cc b, b, c and bmsk.cc b, b, u6 */
    test_rrr bmsk.eq, r0, r0, r2, 0xffffffff, 7, F_Z, 0xff, F_Z
    test_rrr bmsk.eq, r0, r0, r2, 0xdeadbeef, 7, 0, 0xdeadbeef, 0
    test_rri bmsk.ne, r0, r0, 7, 0xcafebabe, 0, 0xbe, 0
    test_rri bmsk.ne, r0, r0, 7, 0xcafebabe, F_Z, 0xcafebabe, F_Z

    /* bmsk_s b, b, u5 */
    test_rri bmsk_s, r0, r0, 0, 0xffffffff, F_ZNCV, 1, F_ZNCV
    test_rri bmsk_s, r1, r1, 7, 0xcafebabe, F_ZNCV, 0xbe, F_ZNCV
    test_rri bmsk_s, r2, r2, 15, 0x12345678, F_ZNCV, 0x5678, F_ZNCV
    test_rri bmsk_s, r3, r3, 30, 0xffffffff, F_ZNCV, 0x7fffffff, F_ZNCV
    test_rri bmsk_s, r12, r12, 31, 0xcafebabe, F_ZNCV, 0xcafebabe, F_ZNCV
    test_rri bmsk_s, r13, r13, 31, 0x80000000, 0, 0x80000000, 0

    test_end
