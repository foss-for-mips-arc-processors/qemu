/*
 * BMSKN: a = b & ~((2 << (c & 31)) - 1)
 */

#include "macros.inc"

    test_begin

    /* bmskn a, b, c */
    test_rrr bmskn, r0, r1, r2, 0xffffffff, 0, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rrr bmskn, r0, r1, r2, 0xffffffff, 7, F_ZNCV, 0xffffff00, F_ZNCV
    test_rrr bmskn, r0, r1, r2, 0xffffffff, 15, F_ZNCV, 0xffff0000, F_ZNCV
    test_rrr bmskn, r0, r1, r2, 0xffffffff, 23, F_ZNCV, 0xff000000, F_ZNCV
    test_rrr bmskn, r0, r1, r2, 0xffffffff, 30, F_ZNCV, 0x80000000, F_ZNCV
    test_rrr bmskn, r0, r1, r2, 0xcafebabe, 31, F_ZNCV, 0, F_ZNCV
    test_rrr bmskn, r0, r1, r2, 0xffffffff, 32, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rrr bmskn, r0, r1, r2, 0xcafebabe, 63, F_ZNCV, 0, F_ZNCV
    test_rrr bmskn, r0, r1, r2, 0xffffffff, 0xffffff03, F_ZNCV, \
             0xfffffff0, F_ZNCV
    test_rrr bmskn, r1, r1, r1, 0xffffffff, 0xffffffff, F_ZNCV, 0, F_ZNCV
    test_rrr bmskn, r1, r1, r1, 0x12345678, 0x12345678, F_ZNCV, \
             0x12000000, F_ZNCV

    /* bmskn a, b, u6 */
    test_rri bmskn, r0, r1, 4, 0xffffffff, F_ZNCV, 0xffffffe0, F_ZNCV
    test_rri bmskn, r0, r1, 31, 0xcafebabe, F_ZNCV, 0, F_ZNCV
    test_rri bmskn, r0, r1, 32, 0xffffffff, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rri bmskn, r0, r1, 63, 0xcafebabe, F_ZNCV, 0, F_ZNCV

    /* bmskn b, b, s12 */
    test_rri bmskn, r1, r1, -1, 0xcafebabe, F_ZNCV, 0, F_ZNCV
    test_rri bmskn, r1, r1, -2048, 0xffffffff, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rri bmskn, r1, r1, 2047, 0xcafebabe, F_ZNCV, 0, F_ZNCV

    /* bmskn a, b, limm and bmskn a, limm, c */
    test_rri bmskn, r0, r1, 0x12345678, 0xffffffff, F_ZNCV, \
             0xfe000000, F_ZNCV
    test_rir bmskn, r0, 0xcafebabe, r2, 7, F_ZNCV, 0xcafeba00, F_ZNCV
    test_rir bmskn, r0, 0xcafebabe, r2, 31, F_ZNCV, 0, F_ZNCV

    /* bmskn.f */
    test_rri bmskn.f, r0, r1, 31, 0xcafebabe, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri bmskn.f, r0, r1, 7, 0xff, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri bmskn.f, r0, r1, 7, 0x12345678, F_ZNCV, 0x12345600, F_C | F_V
    test_rri bmskn.f, r0, r1, 7, 0x80000000, F_ZNCV, 0x80000000, \
             F_N | F_C | F_V
    test_rri bmskn.f, r0, r1, 30, 0x80000000, F_ZNCV, 0x80000000, \
             F_N | F_C | F_V
    test_rri bmskn.f, r0, r1, 30, 0x7fffffff, F_ZNCV, 0, F_Z | F_C | F_V
    test_rri bmskn.f, r0, r1, 7, 0x80000000, 0, 0x80000000, F_N

    /* bmskn.cc b, b, c and bmskn.cc b, b, u6 */
    test_rrr bmskn.eq, r0, r0, r2, 0xffffffff, 7, F_Z, 0xffffff00, F_Z
    test_rrr bmskn.eq, r0, r0, r2, 0xdeadbeef, 7, 0, 0xdeadbeef, 0
    test_rri bmskn.ne, r0, r0, 7, 0xcafebabe, 0, 0xcafeba00, 0
    test_rri bmskn.ne, r0, r0, 7, 0xcafebabe, F_Z, 0xcafebabe, F_Z
    test_rri bmskn.ne, r0, r0, 31, 0xcafebabe, 0, 0, 0

    test_end
