/*
 * RRC: b = (c >> 1) | (C << 31)
 */

#include "macros.inc"

    test_begin

    /* rrc b, c: C is 0 */
    test_rr rrc, r0, r1, 0x12345678, F_ZNV, 0x091a2b3c, F_ZNV
    test_rr rrc, r0, r1, 1, F_ZNV, 0, F_ZNV
    test_rr rrc, r0, r1, 0, F_ZNV, 0, F_ZNV
    test_rr rrc, r0, r1, 0x80000000, F_ZNV, 0x40000000, F_ZNV
    test_rr rrc, r1, r1, 0x12345678, F_ZNV, 0x091a2b3c, F_ZNV

    /* rrc b, c: C is 1 */
    test_rr rrc, r0, r1, 0x12345678, F_ZNCV, 0x891a2b3c, F_ZNCV
    test_rr rrc, r0, r1, 0, F_ZNCV, 0x80000000, F_ZNCV
    test_rr rrc, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr rrc, r0, r1, 1, F_ZNCV, 0x80000000, F_ZNCV
    test_rr rrc, r1, r1, 0x55555555, F_ZNCV, 0xaaaaaaaa, F_ZNCV
    test_rr rrc, r1, r1, 0xfffffffe, F_ZNCV, 0xffffffff, F_ZNCV

    /* rrc b, u6 */
    test_ri rrc, r0, 0, F_ZNV, 0, F_ZNV
    test_ri rrc, r0, 0, F_ZNCV, 0x80000000, F_ZNCV
    test_ri rrc, r0, 1, F_ZNV, 0, F_ZNV
    test_ri rrc, r0, 1, F_ZNCV, 0x80000000, F_ZNCV
    test_ri rrc, r0, 2, F_ZNV, 1, F_ZNV
    test_ri rrc, r0, 2, F_ZNCV, 0x80000001, F_ZNCV
    test_ri rrc, r0, 0x3f, F_ZNV, 0x1f, F_ZNV
    test_ri rrc, r0, 0x3f, F_ZNCV, 0x8000001f, F_ZNCV

    /* rrc b, limm */
    test_ri rrc, r0, 0x12345678, F_ZNV, 0x091a2b3c, F_ZNV
    test_ri rrc, r0, 0x12345678, F_ZNCV, 0x891a2b3c, F_ZNCV
    test_ri rrc, r0, 0xc0000000, F_ZNV, 0x60000000, F_ZNV
    test_ri rrc, r0, 0xc0000000, F_ZNCV, 0xe0000000, F_ZNCV
    test_ri rrc, r0, 0x80000001, F_ZNV, 0x40000000, F_ZNV
    test_ri rrc, r0, 0x80000001, F_ZNCV, 0xc0000000, F_ZNCV

    /* rrc.f */
    test_rr rrc.f, r0, r1, 0, F_ZNV, 0, F_Z | F_V
    test_rr rrc.f, r0, r1, 0, F_ZNCV, 0x80000000, F_N | F_V
    test_rr rrc.f, r0, r1, 1, F_ZNV, 0, F_Z | F_C | F_V
    test_rr rrc.f, r0, r1, 1, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr rrc.f, r0, r1, 2, F_ZNV, 1, F_V
    test_rr rrc.f, r0, r1, 0xffffffff, F_ZNV, 0x7fffffff, F_C | F_V
    test_rr rrc.f, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_N | F_C | F_V
    test_rr rrc.f, r0, r1, 0x80000000, F_ZNV, 0x40000000, F_V
    test_rr rrc.f, r0, r1, 0x80000000, F_ZNCV, 0xc0000000, F_N | F_V
    test_rr rrc.f, r0, r1, 1, F_C, 0x80000000, F_N | F_C
    test_ri rrc.f, r0, 0, F_ZNV, 0, F_Z | F_V
    test_ri rrc.f, r0, 0, F_ZNCV, 0x80000000, F_N | F_V
    test_ri rrc.f, r0, 1, F_ZNV, 0, F_Z | F_C | F_V
    test_ri rrc.f, r0, 0x3f, F_ZNCV, 0x8000001f, F_N | F_C | F_V
    test_ri rrc.f, r0, 0x80000000, F_ZNV, 0x40000000, F_V
    test_ri rrc.f, r0, 0x80000000, F_ZNCV, 0xc0000000, F_N | F_V
    test_ri rrc.f, r0, 0xcafebabe, F_ZNCV, 0xe57f5d5f, F_N | F_V

    test_end
