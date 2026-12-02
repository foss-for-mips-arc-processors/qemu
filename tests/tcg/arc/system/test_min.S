/*
 * MIN: a = min(b, c), signed
 */

#include "macros.inc"

    test_begin

    /* min a, b, c */
    test_rrr min, r0, r1, r2, 5, 3, F_ZNCV, 3, F_ZNCV
    test_rrr min, r0, r1, r2, 3, 5, F_ZNCV, 3, F_ZNCV
    test_rrr min, r0, r1, r2, 0xdeadbeef, 0xdeadbeef, F_ZNCV, \
             0xdeadbeef, F_ZNCV
    test_rrr min, r0, r1, r2, 0xffffffff, 0xfffffffe, F_ZNCV, \
             0xfffffffe, F_ZNCV
    test_rrr min, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 0xffffffff, F_ZNCV
    test_rrr min, r0, r1, r2, 0x7fffffff, 0x80000000, F_ZNCV, \
             0x80000000, F_ZNCV

    /* min a, b, u6 */
    test_rri min, r0, r1, 5, 100, F_ZNCV, 5, F_ZNCV
    test_rri min, r0, r1, 50, 2, F_ZNCV, 2, F_ZNCV
    test_rri min, r0, r1, 1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV

    /* min b, b, s12 */
    test_rri min, r1, r1, 1000, 2000, F_ZNCV, 1000, F_ZNCV
    test_rri min, r1, r1, -100, 5, F_ZNCV, 0xffffff9c, F_ZNCV
    test_rri min, r1, r1, -2048, 0, F_ZNCV, 0xfffff800, F_ZNCV

    /* min a, b, limm and min a, limm, c */
    test_rri min, r0, r1, 0x10000000, 0x12345678, F_ZNCV, 0x10000000, F_ZNCV
    test_rri min, r0, r1, 0x12345678, 0x10000000, F_ZNCV, 0x10000000, F_ZNCV
    test_rir min, r0, 0x12345678, r2, 0x10000000, F_ZNCV, 0x10000000, F_ZNCV
    test_rir min, r0, 0x80000000, r2, 0, F_ZNCV, 0x80000000, F_ZNCV

    /* min.f */
    test_rrr min.f, r0, r1, r2, 5, 5, F_N | F_V, 5, F_Z | F_C
    test_rrr min.f, r0, r1, r2, 5, 3, F_ZNCV, 3, F_C
    test_rrr min.f, r0, r1, r2, 3, 5, F_ZNCV, 3, F_N
    test_rrr min.f, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 0xffffffff, F_N
    test_rrr min.f, r0, r1, r2, 1, 0xffffffff, F_ZNCV, 0xffffffff, F_C
    test_rrr min.f, r0, r1, r2, 0x7fffffff, 0x80000000, F_ZNCV, \
             0x80000000, F_N | F_C | F_V
    test_rrr min.f, r0, r1, r2, 0x80000000, 0x7fffffff, F_ZNCV, \
             0x80000000, F_V
    test_rri min.f, r0, r1, 0x12345678, 0, F_ZNCV, 0, F_N
    test_rri min.f, r0, r1, 0x12345678, 0x12345679, 0, 0x12345678, F_C

    /* min.cc b, b, c, min.cc b, b, u6 and min.cc b, b, limm */
    test_rrr min.eq, r0, r0, r2, 10, 1, F_Z, 1, F_Z
    test_rrr min.eq, r0, r0, r2, 10, 1, 0, 10, 0
    test_rri min.ne, r0, r0, 7, 50, 0, 7, 0
    test_rri min.ne, r0, r0, 7, 50, F_Z, 50, F_Z
    test_rri min.cs, r0, r0, 0x10000000, 0x12345678, F_C, 0x10000000, F_C
    test_rri min.cs, r0, r0, 0x10000000, 0x12345678, 0, 0x12345678, 0

    test_end
