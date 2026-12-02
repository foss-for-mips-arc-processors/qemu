/*
 * ROL: b = (c << 1) | (c >> 31)
 */

#include "macros.inc"

    test_begin

    /* rol b, c */
    test_rr rol, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr rol, r0, r1, 1, F_ZNCV, 2, F_ZNCV
    test_rr rol, r0, r1, 0x12345678, F_ZNCV, 0x2468acf0, F_ZNCV
    test_rr rol, r0, r1, 0x80000000, F_ZNCV, 1, F_ZNCV
    test_rr rol, r0, r1, 0xc0000000, F_ZNCV, 0x80000001, F_ZNCV
    test_rr rol, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr rol, r0, r1, 0x55555555, F_ZNCV, 0xaaaaaaaa, F_ZNCV
    test_rr rol, r0, r1, 0xaaaaaaaa, F_ZNCV, 0x55555555, F_ZNCV
    test_rr rol, r0, r1, 0x80000000, 0, 1, 0
    test_rr rol, r1, r1, 0x12345678, F_ZNCV, 0x2468acf0, F_ZNCV
    test_rr rol, r1, r1, 0xc0000000, F_ZNCV, 0x80000001, F_ZNCV

    /* rol b, u6 */
    test_ri rol, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri rol, r0, 1, F_ZNCV, 2, F_ZNCV
    test_ri rol, r0, 5, F_ZNCV, 10, F_ZNCV
    test_ri rol, r0, 0x3f, F_ZNCV, 0x7e, F_ZNCV

    /* rol b, limm */
    test_ri rol, r0, 0x12345678, F_ZNCV, 0x2468acf0, F_ZNCV
    test_ri rol, r0, 0x80000000, F_ZNCV, 1, F_ZNCV
    test_ri rol, r0, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_ri rol, r0, 0xcafebabe, F_ZNCV, 0x95fd757d, F_ZNCV

    /* rol.f */
    test_rr rol.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_V
    test_rr rol.f, r0, r1, 1, F_ZNCV, 2, F_V
    test_rr rol.f, r0, r1, 0x80000000, F_ZNCV, 1, F_C | F_V
    test_rr rol.f, r0, r1, 0x40000000, F_ZNCV, 0x80000000, F_N | F_V
    test_rr rol.f, r0, r1, 0xc0000000, F_ZNCV, 0x80000001, F_N | F_C | F_V
    test_rr rol.f, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_N | F_C | F_V
    test_rr rol.f, r0, r1, 0x80000001, F_ZNCV, 3, F_C | F_V
    test_rr rol.f, r0, r1, 0xc0000000, 0, 0x80000001, F_N | F_C
    test_ri rol.f, r0, 0, F_ZNCV, 0, F_Z | F_V
    test_ri rol.f, r0, 0x3f, F_ZNCV, 0x7e, F_V
    test_ri rol.f, r0, 0x80000000, F_ZNCV, 1, F_C | F_V
    test_ri rol.f, r0, 0x40000000, F_ZNCV, 0x80000000, F_N | F_V
    test_ri rol.f, r0, 0xc0000000, F_ZNCV, 0x80000001, F_N | F_C | F_V

    test_end
