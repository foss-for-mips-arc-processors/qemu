/*
 * MOV and MOV_S: b = c
 */

#include "macros.inc"

    test_begin

    /* mov b, c */
    test_rr mov, r0, r1, 0xdeadbeef, F_ZNCV, 0xdeadbeef, F_ZNCV
    test_rr mov, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr mov, r1, r1, 0x12345678, F_ZNCV, 0x12345678, F_ZNCV

    /* mov b, u6 */
    test_ri mov, r0, 5, F_ZNCV, 5, F_ZNCV
    test_ri mov, r0, 63, F_ZNCV, 63, F_ZNCV

    /* mov b, s12 */
    test_ri mov, r0, 1000, F_ZNCV, 1000, F_ZNCV
    test_ri mov, r0, 2047, F_ZNCV, 2047, F_ZNCV
    test_ri mov, r0, -1, F_ZNCV, 0xffffffff, F_ZNCV
    test_ri mov, r0, -100, F_ZNCV, 0xffffff9c, F_ZNCV
    test_ri mov, r0, -2048, F_ZNCV, 0xfffff800, F_ZNCV

    /* mov b, limm */
    test_ri mov, r0, 0x12345678, F_ZNCV, 0x12345678, F_ZNCV
    test_ri mov, r0, 0x80000000, F_ZNCV, 0x80000000, F_ZNCV
    test_ri mov, r0, 0xfffffffe, F_ZNCV, 0xfffffffe, F_ZNCV

    /* mov.f */
    test_rr mov.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr mov.f, r0, r1, 1, F_ZNCV, 1, F_C | F_V
    test_rr mov.f, r0, r1, 0x80000000, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr mov.f, r0, r1, 0x80000000, 0, 0x80000000, F_N
    test_ri mov.f, r0, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_ri mov.f, r0, -1, F_ZNCV, 0xffffffff, F_N | F_C | F_V
    test_ri mov.f, r0, 0x80000000, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_ri mov.f, r0, 0x12345678, F_ZNCV, 0x12345678, F_C | F_V
    test_ri mov.f, r0, 0x12345678, F_Z, 0x12345678, 0

    /* mov.cc b, c, mov.cc b, u6 and mov.cc b, limm */
    test_ri mov.eq, r0, 0xbeef, F_Z, 0xbeef, F_Z
    test_ri mov.eq, r0, 0xbeef, 0, POISON, 0
    test_ri mov.ne, r0, 1, 0, 1, 0
    test_ri mov.ne, r0, 1, F_Z, POISON, F_Z
    test_ri mov.mi, r0, 0x12345678, F_N, 0x12345678, F_N
    test_ri mov.mi, r0, 0x12345678, 0, POISON, 0
    test_ri mov.cs, r0, 0x80000000, F_C, 0x80000000, F_C
    test_ri mov.cs, r0, 0x80000000, 0, POISON, 0
    test_ri mov.vs, r0, 0xdead, F_V, 0xdead, F_V
    test_ri mov.vs, r0, 0xdead, F_N | F_C, POISON, F_N | F_C
    test_rr mov.cc, r0, r1, 0xcafe, 0, 0xcafe, 0
    test_rr mov.cc, r0, r1, 0xcafe, F_C, POISON, F_C
    test_ri mov.ge, r0, 42, 0, 42, 0
    test_ri mov.ge, r0, 42, F_N, POISON, F_N
    test_ri mov.eq.f, r0, 0x80000000, F_Z, 0x80000000, F_N
    test_ri mov.eq.f, r0, 0x80000000, 0, POISON, 0

    /* mov_s b, u8 */
    test_ri mov_s, r0, 5, F_ZNCV, 5, F_ZNCV
    test_ri mov_s, r1, 255, F_ZNCV, 255, F_ZNCV
    test_ri mov_s, r2, 0, F_ZNCV, 0, F_ZNCV
    test_ri mov_s, r12, 100, 0, 100, 0

    /* mov_s h, s3 */
    test_ri mov_s, r17, 6, F_ZNCV, 6, F_ZNCV
    test_ri mov_s, r17, 0, F_ZNCV, 0, F_ZNCV
    test_ri mov_s, r17, -1, F_ZNCV, 0xffffffff, F_ZNCV
    test_ri mov_s, r5, 3, 0, 3, 0

    /* mov_s g, h and mov_s g, limm */
    test_rr mov_s, r17, r5, 0xcafe, F_ZNCV, 0xcafe, F_ZNCV
    test_rr mov_s, r5, r5, 42, F_ZNCV, 42, F_ZNCV
    test_rr mov_s, r0, r17, 0x80000000, 0, 0x80000000, 0
    test_ri mov_s, r17, 0x12345678, F_ZNCV, 0x12345678, F_ZNCV

    /* mov_s.ne b, h */
    test_rr mov_s.ne, r0, r17, 0xaa, 0, 0xaa, 0
    test_rr mov_s.ne, r0, r17, 0xaa, F_Z, POISON, F_Z
    test_rr mov_s.ne, r12, r5, 0x12345678, F_N | F_C | F_V, \
            0x12345678, F_N | F_C | F_V

    test_end
