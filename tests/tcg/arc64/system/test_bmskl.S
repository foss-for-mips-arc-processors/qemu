/*
 * BMSKL: a = b & ((2 << (c & 63)) - 1)
 */

#include "macros64.inc"

    test_begin

    /* bmskl a, b, c */
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000001, \
             F_ZNCV, 0x0000000000000003, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000007, \
             F_ZNCV, 0x00000000000000ff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000001e, \
             F_ZNCV, 0x000000007fffffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000001f, \
             F_ZNCV, 0x00000000ffffffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000020, \
             F_ZNCV, 0x00000001ffffffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000021, \
             F_ZNCV, 0x00000003ffffffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000027, \
             F_ZNCV, 0x000000ffffffffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003e, \
             F_ZNCV, 0x7fffffffffffffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003f, \
             F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000040, \
             F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000041, \
             F_ZNCV, 0x0000000000000003, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x000000000000007f, \
             F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0x000000010000000f, \
             F_ZNCV, 0x000000000000ffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xffffffffffffffff, 0xffffffffffffffe3, \
             F_ZNCV, 0x0000000fffffffff, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0x123456789abcdef0, 0x8000000000000027, \
             F_ZNCV, 0x000000789abcdef0, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0xcafebabedeadbeef, 0x000000000000003f, \
             F_ZNCV, 0xcafebabedeadbeef, F_ZNCV
    testl_rrr bmskl, r0, r1, r2, 0x8000000000000000, 0x000000000000003e, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr bmskl, r1, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rrr bmskl, r2, r1, r2, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rrr bmskl, r1, r1, r1, 0x2000000000000021, 0x2000000000000021, \
             F_ZNCV, 0x0000000000000021, F_ZNCV
    testl_rrr bmskl, r13, r14, r15, 0xffffffffffffffff, 0x0, F_ZNCV, \
             0x0000000000000001, F_ZNCV

    /* bmskl a, b, u6 */
    testl_rri bmskl, r0, r1, 0, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri bmskl, r0, r1, 15, 0x123456789abcdef0, F_ZNCV, \
             0x000000000000def0, F_ZNCV
    testl_rri bmskl, r0, r1, 31, 0xffffffffffffffff, F_ZNCV, \
             0x00000000ffffffff, F_ZNCV
    testl_rri bmskl, r0, r1, 32, 0xffffffffffffffff, F_ZNCV, \
             0x00000001ffffffff, F_ZNCV
    testl_rri bmskl, r0, r1, 47, 0xcafebabedeadbeef, F_ZNCV, \
             0x0000babedeadbeef, F_ZNCV
    testl_rri bmskl, r0, r1, 63, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rri bmskl, r0, r1, 62, 0xffffffffffffffff, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV

    /* bmskl b, b, s12 */
    testl_rri bmskl, r1, r1, 64, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri bmskl, r1, r1, 100, 0x123456789abcdef0, F_ZNCV, \
             0x000000189abcdef0, F_ZNCV
    testl_rri bmskl, r1, r1, -1, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rri bmskl, r1, r1, 2047, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rri bmskl, r1, r1, -2048, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri bmskl, r1, r1, -2047, 0xcafebabedeadbeef, F_ZNCV, \
             0x0000000000000003, F_ZNCV

    /* bmskl a, b, limm and bmskl a, limm, c */

    /* only the lower 6 bits of limm are used */
    testl_rri bmskl, r0, r1, 0x12345678, 0xffffffffffffffff, F_ZNCV, \
             0x01ffffffffffffff, F_ZNCV
    testl_rri bmskl, r0, r1, -305419896, 0xffffffffffffffff, F_ZNCV, \
             0x00000000000001ff, F_ZNCV
    testl_rri bmskl, r0, r1, 0xcafebabe, 0xffffffffffffffff, F_ZNCV, \
             0x7fffffffffffffff, F_ZNCV
    testl_rri bmskl, r0, r1, 0x80000000, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri bmskl, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffffffffff, F_ZNCV
    testl_rri bmskl, r0, r1, 0x64, 0xffffffffffffffff, F_ZNCV, \
             0x0000001fffffffff, F_ZNCV
    testl_rir bmskl, r0, 0xcafebabe, r2, 0x0, F_ZNCV, 0x0, F_ZNCV
    testl_rir bmskl, r0, 0x12345678, r2, 0x3f, F_ZNCV, 0x12345678, F_ZNCV
    testl_rir bmskl, r0, 0xcafebabe, r2, 0x1f, F_ZNCV, 0xcafebabe, F_ZNCV

    /* bmskl.f */
    testl_rrr bmskl.f, r0, r1, r2, 0x0123456700000000, 0x000000000000001f, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bmskl.f, r0, r1, r2, 0x0123456789abcdef, 0x000000000000001f, \
             F_ZNCV, 0x0000000089abcdef, F_C | F_V
    testl_rrr bmskl.f, r0, r1, r2, 0x0123456789abcdef, 0x0000000000000020, \
             F_ZNCV, 0x0000000189abcdef, F_C | F_V
    testl_rrr bmskl.f, r0, r1, r2, 0x8000000000000000, 0x000000000000003e, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bmskl.f, r0, r1, r2, 0x8000000000000000, 0x000000000000003f, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr bmskl.f, r0, r1, r2, 0xfedcba9876543210, 0x0000000000000037, \
             F_ZNCV, 0x00dcba9876543210, F_C | F_V
    testl_rrr bmskl.f, r0, r1, r2, 0xffffffff, 0x3f, F_ZNCV, \
             0xffffffff, F_C | F_V
    testl_rrr bmskl.f, r0, r1, r2, 0x0000000100000000, 0x000000000000001f, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr bmskl.f, r0, r1, r2, 0xffffffff00000000, 0x000000000000001f, 0, \
             0x0, F_Z
    testl_rrr bmskl.f, r0, r1, r2, 0xffffffff00000000, 0x0000000000000020, 0, \
             0x0000000100000000, 0
    testl_rrr bmskl.f, r0, r1, r2, 0x8000000000000000, 0x000000000000007f, 0, \
             0x8000000000000000, F_N
    testl_rrr bmskl.f, r0, r1, r2, 0x8000000000000001, 0x0, 0, \
             0x0000000000000001, 0
    testl_rrr bmskl.f, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003e, \
             F_C, 0x7fffffffffffffff, F_C
    testl_rrr bmskl.f, r0, r1, r2, 0xffffffffffffffff, 0x000000000000003f, \
             F_V, 0xffffffffffffffff, F_N | F_V
    testl_rrr bmskl.f, r0, r1, r2, 0x0, 0x3f, F_Z | F_N, 0x0, F_Z
    testl_rri bmskl.f, r0, r1, 31, 0x0123456700000000, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rri bmskl.f, r0, r1, 63, 0xffffffffffffffff, 0, \
             0xffffffffffffffff, F_N
    testl_rri bmskl.f, r0, r1, 62, 0x8000000000000000, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rri bmskl.f, r0, r1, 32, 0xffffffff80000000, F_ZNCV, \
             0x0000000180000000, F_C | F_V

    /* bmskl.cc b, b, c and bmskl.cc b, b, u6 and bmskl.cc b, b, limm */
    testl_rrr bmskl.eq, r0, r0, r2, 0xffffffffffffffff, 0x0000000000000027, \
             F_Z, 0x000000ffffffffff, F_Z
    testl_rrr bmskl.eq, r0, r0, r2, 0xffffffffffffffff, 0x0000000000000027, 0, \
             0xffffffffffffffff, 0
    testl_rrr bmskl.ne, r0, r0, r2, 0xcafebabedeadbeef, 0x0000000000000028, 0, \
             0x000000bedeadbeef, 0
    testl_rrr bmskl.ne, r0, r0, r2, 0xcafebabedeadbeef, 0x0000000000000028, \
             F_ZNCV, 0xcafebabedeadbeef, F_ZNCV
    testl_rri bmskl.eq, r0, r0, 40, 0xffffffffffffffff, F_Z, \
             0x000001ffffffffff, F_Z
    testl_rri bmskl.eq, r0, r0, 40, 0xffffffffffffffff, F_C, \
             0xffffffffffffffff, F_C
    testl_rri bmskl.cs, r0, r0, 33, 0xffffffffffffffff, F_C, \
             0x00000003ffffffff, F_C
    testl_rri bmskl.cs, r0, r0, 33, 0xffffffffffffffff, F_N | F_V, \
             0xffffffffffffffff, F_N | F_V
    testl_rri bmskl.mi, r0, r0, 0x12345678, 0xffffffffffffffff, F_N, \
             0x01ffffffffffffff, F_N
    testl_rri bmskl.mi, r0, r0, 0x12345678, 0xffffffffffffffff, F_Z, \
             0xffffffffffffffff, F_Z
    testl_rri bmskl.pl, r0, r0, -305419896, 0xffffffffffffffff, 0, \
             0x00000000000001ff, 0
    testl_rri bmskl.pl, r0, r0, -305419896, 0xffffffffffffffff, F_N, \
             0xffffffffffffffff, F_N
    testl_rrr bmskl.vs, r0, r0, r2, 0xcafebabedeadbeef, 0x0000000000000027, \
             F_V, 0x000000bedeadbeef, F_V
    testl_rrr bmskl.vc, r0, r0, r2, 0xcafebabedeadbeef, 0x0000000000000027, \
             F_V, 0xcafebabedeadbeef, F_V

    test_end
