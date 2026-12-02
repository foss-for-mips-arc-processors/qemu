/*
 * AND and AND_S: a = b & c
 */

#include "macros.inc"

    test_begin

    /* and a, b, c */
    test_rrr and, r0, r1, r2, 0xf0f0f0f0, 0x0f0f0f0f, F_ZNCV, 0, F_ZNCV
    test_rrr and, r0, r1, r2, 0x12345678, 0xffffffff, F_ZNCV, \
             0x12345678, F_ZNCV
    test_rrr and, r0, r1, r1, 0xdeadbeef, 0xdeadbeef, F_ZNCV, \
             0xdeadbeef, F_ZNCV

    /* and a, b, u6 */
    test_rri and, r0, r1, 0x3f, 0x12345678, F_ZNCV, 0x38, F_ZNCV

    /* and b, b, s12 */
    test_rri and, r1, r1, 0xff, 0x12345678, F_ZNCV, 0x78, F_ZNCV
    test_rri and, r1, r1, -16, 0x12345678, F_ZNCV, 0x12345670, F_ZNCV

    /* and a, b, limm and and a, limm, c */
    test_rri and, r0, r1, 0xffff0000, 0x12345678, F_ZNCV, 0x12340000, F_ZNCV
    test_rir and, r0, 0x12345678, r2, 0xff00ff00, F_ZNCV, 0x12005600, F_ZNCV

    /* and.f */
    test_rrr and.f, r0, r1, r2, 0xf0f0f0f0, 0x0f0f0f0f, F_ZNCV, \
             0, F_Z | F_C | F_V
    test_rrr and.f, r0, r1, r2, 0x80000001, 0x80000001, F_ZNCV, \
             0x80000001, F_N | F_C | F_V
    test_rri and.f, r0, r1, 0xff, 0x12345678, F_ZNCV, 0x78, F_C | F_V
    test_rrr and.f, r0, r1, r2, 0x80000001, 0x80000001, 0, 0x80000001, F_N

    /* and.cc b, b, u6 and and.cc b, b, limm */
    test_rri and.eq, r0, r0, 0x30, 0xffff, F_Z, 0x30, F_Z
    test_rri and.eq, r0, r0, 0x30, 0xffff, 0, 0xffff, 0
    test_rri and.eq, r0, r0, 0x12345678, 0xffffffff, F_Z, 0x12345678, F_Z

    /* and_s b, b, c */
    test_rrr and_s, r1, r1, r2, 0x12345678, 0xffffffff, F_ZNCV, \
             0x12345678, F_ZNCV
    test_rrr and_s, r1, r1, r2, 0xdeadbeef, 0, F_ZNCV, 0, F_ZNCV
    test_rrr and_s, r1, r1, r2, 0x12345678, 0xff, F_ZNCV, 0x78, F_ZNCV
    test_rrr and_s, r12, r12, r13, 0xaaaa5555, 0xffff0000, 0, 0xaaaa0000, 0

    test_end
