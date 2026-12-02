/*
 * ANDL and ANDL_S: a = b & c
 */

#include "macros64.inc"

    test_begin

    /* andl a, b, c */
    testl_rrr andl, r0, r1, r2, 0xf0f0f0f0f0f0f0f0, 0x0f0f0f0f0f0f0f0f, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr andl, r0, r1, r2, 0xffffffffffffffff, 0x123456789abcdef0, \
             F_ZNCV, 0x123456789abcdef0, F_ZNCV
    testl_rrr andl, r0, r1, r2, 0xffffffff00000000, 0xffffffffffffffff, \
             F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_rrr andl, r0, r1, r2, 0x00000000ffffffff, 0xffffffff00000000, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr andl, r0, r1, r2, 0xdeadbeefcafebabe, 0x0123456789abcdef, \
             F_ZNCV, 0x0021046788aa88ae, F_ZNCV
    testl_rrr andl, r0, r1, r2, 0x80000000ffffffff, 0x8000000080000001, \
             F_ZNCV, 0x8000000080000001, F_ZNCV
    testl_rrr andl, r0, r1, r2, 0x00000001ffffffff, 0xfffffffe00000000, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr andl, r0, r1, r2, 0x7fffffff80000000, 0xffffffff80000000, \
             F_ZNCV, 0x7fffffff80000000, F_ZNCV
    testl_rrr andl, r0, r1, r1, 0xdeadbeefcafebabe, 0xdeadbeefcafebabe, \
             F_ZNCV, 0xdeadbeefcafebabe, F_ZNCV
    testl_rrr andl, r1, r1, r2, 0xdeadbeefcafebabe, 0xffff0000ffff0000, \
             F_ZNCV, 0xdead0000cafe0000, F_ZNCV
    testl_rrr andl, r2, r1, r2, 0xdeadbeefcafebabe, 0x00ffff0000ffff00, \
             F_ZNCV, 0x00adbe0000feba00, F_ZNCV
    testl_rrr andl, r1, r1, r1, 0x8000000100000001, 0x8000000100000001, \
             F_ZNCV, 0x8000000100000001, F_ZNCV
    testl_rrr andl, r13, r14, r15, 0x123456789abcdef0, 0xff00ff00ff00ff00, \
             F_ZNCV, 0x120056009a00de00, F_ZNCV

    /* andl a, b, u6 */
    testl_rri andl, r0, r1, 63, 0xffffffffffffffff, F_ZNCV, \
             0x000000000000003f, F_ZNCV
    testl_rri andl, r0, r1, 5, 0x123456789abcdef7, F_ZNCV, \
             0x0000000000000005, F_ZNCV
    testl_rri andl, r0, r1, 0, 0xffffffffffffffff, F_ZNCV, 0x0, F_ZNCV
    testl_rri andl, r0, r1, 1, 0x8000000000000001, F_ZNCV, \
             0x0000000000000001, F_ZNCV

    /* andl b, b, s12: s12 is sign-extended to 64 bits */
    testl_rri andl, r1, r1, -16, 0x123456789abcdef7, F_ZNCV, \
             0x123456789abcdef0, F_ZNCV
    testl_rri andl, r1, r1, -1, 0xcafebabe12345678, F_ZNCV, \
             0xcafebabe12345678, F_ZNCV
    testl_rri andl, r1, r1, 100, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000064, F_ZNCV
    testl_rri andl, r1, r1, 2047, 0xffffffffffffffff, F_ZNCV, \
             0x00000000000007ff, F_ZNCV
    testl_rri andl, r1, r1, -2048, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffff800, F_ZNCV
    testl_rri andl, r1, r1, -2048, 0xffffffff, F_ZNCV, 0xfffff800, F_ZNCV
    testl_rri andl, r1, r1, 255, 0x123456789abcdef7, F_ZNCV, \
             0x00000000000000f7, F_ZNCV

    /* andl a, b, limm and andl a, limm, c */

    /* limm is sign-extended for -0x80000000..0x7fffffff */
    testl_rri andl, r0, r1, -305419896, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffedcba988, F_ZNCV
    testl_rri andl, r0, r1, -305419896, 0x123456789abcdef7, F_ZNCV, \
             0x1234567888888880, F_ZNCV
    testl_rri andl, r0, r1, 0x12345678, 0xffffffffffffffff, F_ZNCV, \
             0x0000000012345678, F_ZNCV
    testl_rri andl, r0, r1, -2049, 0xffffffffffffffff, F_ZNCV, \
             0xfffffffffffff7ff, F_ZNCV
    testl_rri andl, r0, r1, 0x64, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000064, F_ZNCV
    testl_rir andl, r0, -305419896, r2, 0xffffffffffffffff, F_ZNCV, \
             0xffffffffedcba988, F_ZNCV
    testl_rir andl, r0, 0x12345678, r2, 0xffffffffff00ff00, F_ZNCV, \
             0x0000000012005600, F_ZNCV

    /* limm is zero-extended for 0x80000000..0xffffffff */
    testl_rri andl, r0, r1, 0xcafebabe, 0xffffffffffffffff, F_ZNCV, \
             0x00000000cafebabe, F_ZNCV
    testl_rri andl, r0, r1, 0x80000000, 0xffffffffffffffff, F_ZNCV, \
             0x0000000080000000, F_ZNCV
    testl_rri andl, r0, r1, 0xffffffff, 0x123456789abcdef7, F_ZNCV, \
             0x000000009abcdef7, F_ZNCV
    testl_rir andl, r0, 0xcafebabe, r2, 0xffffffffffffffff, F_ZNCV, \
             0x00000000cafebabe, F_ZNCV
    testl_rir andl, r0, 0xffffffff, r2, 0x123456789abcdef7, F_ZNCV, \
             0x000000009abcdef7, F_ZNCV

    /* andl.f */
    testl_rrr andl.f, r0, r1, r2, 0xf0f0f0f0f0f0f0f0, 0x0f0f0f0f0f0f0f0f, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr andl.f, r0, r1, r2, 0xffffffff00000000, 0x00000000ffffffff, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rrr andl.f, r0, r1, r2, 0xffffffff00000000, 0xffffffffffffffff, \
             F_ZNCV, 0xffffffff00000000, F_N | F_C | F_V
    testl_rrr andl.f, r0, r1, r2, 0x00000001ffffffff, 0xffffffff80000000, \
             F_ZNCV, 0x0000000180000000, F_C | F_V
    testl_rrr andl.f, r0, r1, r2, 0x80000000ffffffff, 0x8000000000000000, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr andl.f, r0, r1, r2, 0x7fffffff80000000, 0xffffffff80000000, \
             F_ZNCV, 0x7fffffff80000000, F_C | F_V
    testl_rrr andl.f, r0, r1, r2, 0x00000000f0f0f0f0, 0x0f0f0f0f0f0f0f0f, \
             F_ZNCV, 0x0, F_Z | F_C | F_V
    testl_rri andl.f, r0, r1, 63, 0x123456789abcdef7, F_ZNCV, \
             0x0000000000000037, F_C | F_V
    testl_rri andl.f, r0, r1, 63, 0xffffffffffffffc0, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rri andl.f, r1, r1, -16, 0x8000000000000010, F_ZNCV, \
             0x8000000000000010, F_N | F_C | F_V
    testl_rri andl.f, r0, r1, 0xcafebabe, 0xffffffff00000000, F_ZNCV, \
             0x0, F_Z | F_C | F_V
    testl_rri andl.f, r0, r1, 0xcafebabe, 0xffffffffcafebabe, F_ZNCV, \
             0x00000000cafebabe, F_C | F_V
    testl_rrr andl.f, r0, r1, r2, 0xf0f0f0f0f0f0f0f0, 0x0f0f0f0f0f0f0f0f, 0, \
             0x0, F_Z
    testl_rrr andl.f, r0, r1, r2, 0xffffffff00000000, 0xffffffffffffffff, 0, \
             0xffffffff00000000, F_N
    testl_rrr andl.f, r0, r1, r2, 0x00000000ffffffff, 0xffffffff0000ffff, 0, \
             0x000000000000ffff, 0
    testl_rrr andl.f, r0, r1, r2, 0x8000000000000001, 0x8000000000000001, F_C, \
             0x8000000000000001, F_N | F_C
    testl_rrr andl.f, r0, r1, r2, 0x0000000100000001, 0x0000000000000001, F_V, \
             0x0000000000000001, F_V

    /* andl.cc b, b, c and andl.cc b, b, u6 and andl.cc b, b, limm */
    testl_rrr andl.eq, r0, r0, r2, 0xffffffffffffffff, 0x123456789abcdef0, \
             F_Z, 0x123456789abcdef0, F_Z
    testl_rrr andl.eq, r0, r0, r2, 0xffffffffffffffff, 0x123456789abcdef0, 0, \
             0xffffffffffffffff, 0
    testl_rrr andl.eq, r0, r0, r2, 0xffffffffffffffff, 0x123456789abcdef0, \
             F_N | F_C | F_V, 0xffffffffffffffff, F_N | F_C | F_V
    testl_rrr andl.ne, r0, r0, r2, 0xffffffffffffffff, 0x123456789abcdef0, \
             F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rrr andl.ne, r0, r0, r2, 0xffffffffffffffff, 0x123456789abcdef0, \
             F_N, 0x123456789abcdef0, F_N
    testl_rri andl.eq, r0, r0, 48, 0x123456789abcdef0, F_Z, \
             0x0000000000000030, F_Z
    testl_rri andl.eq, r0, r0, 48, 0x123456789abcdef0, F_C, \
             0x123456789abcdef0, F_C
    testl_rri andl.mi, r0, r0, 0xcafebabe, 0xffffffffffffffff, F_N, \
             0x00000000cafebabe, F_N
    testl_rri andl.mi, r0, r0, 0xcafebabe, 0xffffffffffffffff, F_Z, \
             0xffffffffffffffff, F_Z
    testl_rri andl.cs, r0, r0, -305419896, 0xffffffffffffffff, F_C, \
             0xffffffffedcba988, F_C
    testl_rri andl.cs, r0, r0, -305419896, 0xffffffffffffffff, F_N, \
             0xffffffffffffffff, F_N
    testl_rrr andl.vs, r0, r0, r2, 0xffffffff00000000, 0x0fffffff0000ffff, \
             F_V, 0x0fffffff00000000, F_V
    testl_rrr andl.vs, r0, r0, r2, 0xffffffff00000000, 0x0fffffff0000ffff, \
             F_N | F_C, 0xffffffff00000000, F_N | F_C
    testl_rrr andl.vc, r0, r0, r2, 0xffffffff00000000, 0x0fffffff0000ffff, \
             F_N | F_C, 0x0fffffff00000000, F_N | F_C

    /* andl_s b, b, c: flags are not changed */
    testl_rrr andl_s, r1, r1, r2, 0xffffffffffffffff, 0x123456789abcdef0, \
             F_ZNCV, 0x123456789abcdef0, F_ZNCV
    testl_rrr andl_s, r1, r1, r2, 0xdeadbeefcafebabe, 0xffffffff00000000, \
             F_ZNCV, 0xdeadbeef00000000, F_ZNCV
    testl_rrr andl_s, r0, r0, r3, 0xffffffff00000000, 0x00000000ffffffff, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr andl_s, r12, r12, r13, 0x8000000000000000, 0x8000000000000000, \
             0, 0x8000000000000000, 0
    testl_rrr andl_s, r14, r14, r15, 0x0123456789abcdef, 0xf0f0f0f0f0f0f0f0, \
             F_N, 0x0020406080a0c0e0, F_N
    testl_rrr andl_s, r2, r2, r2, 0xdeadbeefcafebabe, 0xdeadbeefcafebabe, \
             F_ZNCV, 0xdeadbeefcafebabe, F_ZNCV

    test_end
