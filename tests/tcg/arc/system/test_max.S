/*
 * MAX: a = max(b, c), signed
 */

#include "macros.inc"

    test_begin

    /* max a, b, c */
    test_rrr max, r0, r1, r2, 5, 3, F_ZNCV, 5, F_ZNCV
    test_rrr max, r0, r1, r2, 3, 5, F_ZNCV, 5, F_ZNCV
    test_rrr max, r0, r1, r2, 0xdeadbeef, 0xdeadbeef, F_ZNCV, \
             0xdeadbeef, F_ZNCV
    test_rrr max, r0, r1, r2, 0xffffffff, 0xfffffffe, F_ZNCV, \
             0xffffffff, F_ZNCV
    test_rrr max, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 1, F_ZNCV
    test_rrr max, r0, r1, r2, 0x7fffffff, 0x80000000, F_ZNCV, \
             0x7fffffff, F_ZNCV
    test_rrr max, r0, r1, r2, 0x80000000, 0x7fffffff, F_ZNCV, \
             0x7fffffff, F_ZNCV

    /* max a, b, u6 */
    test_rri max, r0, r1, 5, 1, F_ZNCV, 5, F_ZNCV
    test_rri max, r0, r1, 5, 100, F_ZNCV, 100, F_ZNCV
    test_rri max, r0, r1, 63, 0, F_ZNCV, 63, F_ZNCV
    test_rri max, r0, r1, 1, 0xffffffff, F_ZNCV, 1, F_ZNCV

    /* max b, b, s12 */
    test_rri max, r1, r1, 1000, 100, F_ZNCV, 1000, F_ZNCV
    test_rri max, r1, r1, 2047, 0, F_ZNCV, 2047, F_ZNCV
    test_rri max, r1, r1, -100, 5, F_ZNCV, 5, F_ZNCV
    test_rri max, r1, r1, -100, 0xffffff38, F_ZNCV, 0xffffff9c, F_ZNCV
    test_rri max, r1, r1, -2048, 0, F_ZNCV, 0, F_ZNCV

    /* max a, b, limm and max a, limm, c */
    test_rri max, r0, r1, 0x12345678, 0x10000000, F_ZNCV, 0x12345678, F_ZNCV
    test_rri max, r0, r1, 0x12345678, 0x12345679, F_ZNCV, 0x12345679, F_ZNCV
    test_rir max, r0, 0x12345678, r2, 5, F_ZNCV, 0x12345678, F_ZNCV
    test_rir max, r0, 0x80000000, r2, 0, F_ZNCV, 0, F_ZNCV

    /* max.f */
    test_rrr max.f, r0, r1, r2, 5, 5, F_N | F_V, 5, F_Z | F_C
    test_rrr max.f, r0, r1, r2, 5, 3, F_ZNCV, 5, 0
    test_rrr max.f, r0, r1, r2, 3, 5, F_ZNCV, 5, F_N | F_C
    test_rrr max.f, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 1, F_N | F_C
    test_rrr max.f, r0, r1, r2, 1, 0xffffffff, F_ZNCV, 1, 0
    test_rrr max.f, r0, r1, r2, 0x7fffffff, 0x80000000, F_ZNCV, \
             0x7fffffff, F_N | F_V
    test_rrr max.f, r0, r1, r2, 0x80000000, 0x7fffffff, F_ZNCV, \
             0x7fffffff, F_C | F_V
    test_rri max.f, r0, r1, 0x12345678, 0x12345678, F_ZNCV, \
             0x12345678, F_Z | F_C
    test_rri max.f, r0, r1, 0x12345678, 0, 0, 0x12345678, F_N | F_C

    /* max.cc b, b, c, max.cc b, b, u6 and max.cc b, b, limm */
    test_rrr max.eq, r0, r0, r2, 1, 10, F_Z, 10, F_Z
    test_rrr max.eq, r0, r0, r2, 1, 10, 0, 1, 0
    test_rrr max.ne, r0, r0, r2, 5, 7, 0, 7, 0
    test_rrr max.ne, r0, r0, r2, 1, 99, F_Z, 1, F_Z
    test_rri max.cs, r0, r0, 50, 1, F_C, 50, F_C
    test_rri max.cs, r0, r0, 50, 1, 0, 1, 0
    test_rri max.mi, r0, r0, 0x12345678, 0, F_N, 0x12345678, F_N
    test_rri max.mi, r0, r0, 0x12345678, 0, 0, 0, 0

    test_end
