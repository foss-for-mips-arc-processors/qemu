/*
 * SEXHL: a = sign extended b[15:0] to 64 bits
 */

#include "macros64.inc"

    test_begin

    /* sexhl b, c */
    testl_rr sexhl, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexhl, r0, r1, 0x0000000000007fff, F_ZNCV, 0x0000000000007fff, F_ZNCV
    testl_rr sexhl, r0, r1, 0x0000000000008000, F_ZNCV, 0xffffffffffff8000, F_ZNCV
    testl_rr sexhl, r0, r1, 0x000000000000ffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr sexhl, r0, r1, 0x0000000000010000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexhl, r0, r1, 0x0000000000017fff, F_ZNCV, 0x0000000000007fff, F_ZNCV
    testl_rr sexhl, r0, r1, 0x0000000000018000, F_ZNCV, 0xffffffffffff8000, F_ZNCV
    testl_rr sexhl, r0, r1, 0x0000000012345678, F_ZNCV, 0x0000000000005678, F_ZNCV
    testl_rr sexhl, r0, r1, 0x00000000cafebabe, F_ZNCV, 0xffffffffffffbabe, F_ZNCV
    testl_rr sexhl, r0, r1, 0x00000000ffff7fff, F_ZNCV, 0x0000000000007fff, F_ZNCV
    testl_rr sexhl, r0, r1, 0xffffffffffff7fff, F_ZNCV, 0x0000000000007fff, F_ZNCV
    testl_rr sexhl, r0, r1, 0xffffffffffff8000, F_ZNCV, 0xffffffffffff8000, F_ZNCV
    testl_rr sexhl, r0, r1, 0xffffffffffff0000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexhl, r0, r1, 0x1234567812348000, F_ZNCV, 0xffffffffffff8000, F_ZNCV
    testl_rr sexhl, r0, r1, 0x1234567812347fff, F_ZNCV, 0x0000000000007fff, F_ZNCV
    testl_rr sexhl, r0, r1, 0x8000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexhl, r0, r1, 0xffffffffffffffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr sexhl, r0, r1, 0x000000010000ffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr sexhl, r0, r1, 0x7fffffffffff0000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexhl, r0, r1, 0xdeadbeefcafef00d, F_ZNCV, 0xfffffffffffff00d, F_ZNCV
    testl_rr sexhl, r0, r1, 0x00000000000000ff, F_ZNCV, 0x00000000000000ff, F_ZNCV
    testl_rr sexhl, r0, r1, 0x0000000000000080, F_ZNCV, 0x0000000000000080, F_ZNCV
    testl_rr sexhl, r1, r1, 0x1234567812348000, F_ZNCV, 0xffffffffffff8000, F_ZNCV
    testl_rr sexhl, r1, r1, 0xffffffffffff7fff, F_ZNCV, 0x0000000000007fff, F_ZNCV

    /* sexhl b, u6 */
    testl_ri sexhl, r0, 0x0, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_ri sexhl, r0, 0x1, F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_ri sexhl, r0, 0x3f, F_ZNCV, 0x000000000000003f, F_ZNCV

    /* sexhl b, limm */
    testl_ri sexhl, r0, 0x7fff, F_ZNCV, 0x0000000000007fff, F_ZNCV
    testl_ri sexhl, r0, 0x8000, F_ZNCV, 0xffffffffffff8000, F_ZNCV
    testl_ri sexhl, r0, 0xffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_ri sexhl, r0, 0x12345678, F_ZNCV, 0x0000000000005678, F_ZNCV
    testl_ri sexhl, r0, 0xcafebabe, F_ZNCV, 0xffffffffffffbabe, F_ZNCV
    testl_ri sexhl, r0, 0x12340000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_ri sexhl, r0, 0xffff7fff, F_ZNCV, 0x0000000000007fff, F_ZNCV

    /* sexhl.f */
    testl_rr sexhl.f, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexhl.f, r0, r1, 0x0000000000007fff, F_ZNCV, 0x0000000000007fff, F_C | F_V
    testl_rr sexhl.f, r0, r1, 0x0000000000008000, F_ZNCV, 0xffffffffffff8000, F_N | F_C | F_V
    testl_rr sexhl.f, r0, r1, 0x000000000000ffff, F_ZNCV, 0xffffffffffffffff, F_N | F_C | F_V
    testl_rr sexhl.f, r0, r1, 0x0000123456780000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexhl.f, r0, r1, 0x0000123456788000, F_ZNCV, 0xffffffffffff8000, F_N | F_C | F_V
    testl_rr sexhl.f, r0, r1, 0x8000000000008000, F_ZNCV, 0xffffffffffff8000, F_N | F_C | F_V
    testl_rr sexhl.f, r0, r1, 0x8000000000000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexhl.f, r0, r1, 0x0000000000008000, 0, 0xffffffffffff8000, F_N
    testl_rr sexhl.f, r0, r1, 0x0000000000007fff, F_Z | F_N, 0x0000000000007fff, 0
    testl_rr sexhl.f, r0, r1, 0x0000000000000000, F_C | F_V, 0x0000000000000000, F_Z | F_C | F_V
    testl_ri sexhl.f, r0, 0x0, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_ri sexhl.f, r0, 0x8000, F_ZNCV, 0xffffffffffff8000, F_N | F_C | F_V
    testl_ri sexhl.f, r0, 0xcafebabe, F_C, 0xffffffffffffbabe, F_N | F_C
    testl_ri sexhl.f, r0, 0x12340000, F_V, 0x0000000000000000, F_Z | F_V
    testl_ri sexhl.f, r0, 0x7fff, 0, 0x0000000000007fff, 0
    testl_ri sexhl.f, r0, 0xffff, 0, 0xffffffffffffffff, F_N

    test_end
