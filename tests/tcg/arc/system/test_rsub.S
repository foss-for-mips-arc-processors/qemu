/*
 * RSUB: a = c - b
 */

#include "macros.inc"

    test_begin

    /* rsub a, b, c */
    test_rrr rsub, r0, r1, r2, 5, 12, F_ZNCV, 7, F_ZNCV
    test_rrr rsub, r0, r1, r2, 12, 5, F_ZNCV, 0xfffffff9, F_ZNCV
    test_rrr rsub, r0, r1, r2, 0, 0, F_ZNCV, 0, F_ZNCV
    test_rrr rsub, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 2, F_ZNCV
    test_rrr rsub, r0, r1, r2, 1, 0xffffffff, F_ZNCV, 0xfffffffe, F_ZNCV
    test_rrr rsub, r1, r1, r2, 7, 100, F_ZNCV, 93, F_ZNCV
    test_rrr rsub, r1, r1, r1, 0xcafebabe, 0xcafebabe, F_ZNCV, 0, F_ZNCV

    /* rsub a, b, u6 */
    test_rri rsub, r0, r1, 5, 2, F_ZNCV, 3, F_ZNCV
    test_rri rsub, r0, r1, 2, 5, F_ZNCV, 0xfffffffd, F_ZNCV
    test_rri rsub, r0, r1, 63, 0, F_ZNCV, 63, F_ZNCV
    test_rri rsub, r0, r1, 63, 63, F_ZNCV, 0, F_ZNCV
    test_rri rsub, r0, r1, 1, 0xffffffff, F_ZNCV, 2, F_ZNCV
    test_rri rsub, r1, r1, 50, 10, F_ZNCV, 40, F_ZNCV

    /* rsub b, b, s12 */
    test_rri rsub, r1, r1, 100, 10, F_ZNCV, 90, F_ZNCV
    test_rri rsub, r1, r1, 100, 100, F_ZNCV, 0, F_ZNCV
    test_rri rsub, r1, r1, 1000, 2000, F_ZNCV, 0xfffffc18, F_ZNCV
    test_rri rsub, r1, r1, -100, 5, F_ZNCV, 0xffffff97, F_ZNCV
    test_rri rsub, r1, r1, -2048, 0, F_ZNCV, 0xfffff800, F_ZNCV
    test_rri rsub, r1, r1, 2047, 0, F_ZNCV, 2047, F_ZNCV

    /* rsub a, b, limm */
    test_rri rsub, r0, r1, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV
    test_rri rsub, r0, r1, 0x12345678, 0x12345678, F_ZNCV, 0, F_ZNCV
    test_rri rsub, r0, r1, 0x12345678, 1, F_ZNCV, 0x12345677, F_ZNCV
    test_rri rsub, r0, r1, 0x80000000, 0, F_ZNCV, 0x80000000, F_ZNCV
    test_rri rsub, r0, r1, 0xffffffff, 0xfffffffe, F_ZNCV, 1, F_ZNCV

    /* rsub a, limm, c */
    test_rir rsub, r0, 0x12345678, r2, 0x100, F_ZNCV, 0xedcbaa88, F_ZNCV
    test_rir rsub, r0, 0, r2, 0xcafebabe, F_ZNCV, 0xcafebabe, F_ZNCV
    test_rir rsub, r0, 0x100, r2, 0, F_ZNCV, 0xffffff00, F_ZNCV

    /* rsub.f: C is the borrow of c - b */
    test_rrr rsub.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    test_rrr rsub.f, r0, r1, r2, 2, 1, F_ZNCV, 0xffffffff, F_N | F_C
    test_rrr rsub.f, r0, r1, r2, 1, 2, F_ZNCV, 1, 0
    test_rrr rsub.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z
    test_rrr rsub.f, r0, r1, r2, 1, 0, F_ZNCV, 0xffffffff, F_N | F_C
    test_rrr rsub.f, r0, r1, r2, 1, 0x80000000, F_ZNCV, 0x7fffffff, F_V
    test_rrr rsub.f, r0, r1, r2, 0xffffffff, 0x7fffffff, F_ZNCV, \
             0x80000000, F_N | F_C | F_V
    test_rrr rsub.f, r0, r1, r2, 0xffffffff, 0xfffffffe, F_ZNCV, \
             0xffffffff, F_N | F_C
    test_rrr rsub.f, r1, r1, r2, 7, 10, F_ZNCV, 3, 0
    test_rri rsub.f, r0, r1, 63, 63, F_ZNCV, 0, F_Z
    test_rri rsub.f, r1, r1, -5, 5, F_ZNCV, 0xfffffff6, F_N
    test_rri rsub.f, r0, r1, 0x12345678, 0x12345678, F_ZNCV, 0, F_Z

    /* rsub.cc: the result is b when the condition is false */
    test_rrr rsub.eq, r0, r0, r1, 7, 100, F_Z, 93, F_Z
    test_rrr rsub.eq, r0, r0, r1, 7, 100, 0, 7, 0
    test_rrr rsub.ne, r0, r0, r1, 50, 200, 0, 150, 0
    test_rrr rsub.ne, r0, r0, r1, 50, 200, F_Z, 50, F_Z
    test_rri rsub.mi, r0, r0, 50, 5, F_N, 45, F_N
    test_rri rsub.mi, r0, r0, 50, 5, 0, 5, 0
    test_rri rsub.cs, r0, r0, 0x12345678, 0x10, F_C, 0x12345668, F_C
    test_rri rsub.cs, r0, r0, 0x12345678, 0x10, 0, 0x10, 0
    test_rrr rsub.vs, r0, r0, r1, 1, 100, F_V, 99, F_V
    test_rrr rsub.vs, r0, r0, r1, 1, 100, F_N | F_C, 1, F_N | F_C

    test_end
