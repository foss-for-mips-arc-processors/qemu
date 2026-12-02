/*
 * ABSL: a = |b|, as a 64-bit value
 *
 * ABSL.F sets Z for a zero result, N and V for 0x8000000000000000 (it has no
 * positive counterpart) and C to bit 63 of the source.
 */

#include "macros64.inc"

    test_begin

    /* absl b, c */
    testl_rr absl, r0, r1, 10, F_ZNCV, 10, F_ZNCV
    testl_rr absl, r0, r1, 0xfffffffffffffff6, F_ZNCV, 10, F_ZNCV
    testl_rr absl, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    testl_rr absl, r0, r1, 0xffffffffffffffff, F_ZNCV, 1, F_ZNCV
    testl_rr absl, r0, r1, 0x7fffffffffffffff, F_ZNCV, 0x7fffffffffffffff, \
             F_ZNCV
    testl_rr absl, r0, r1, 0x8000000000000001, F_ZNCV, 0x7fffffffffffffff, \
             F_ZNCV
    testl_rr absl, r0, r1, 0x8000000000000000, F_ZNCV, 0x8000000000000000, \
             F_ZNCV
    testl_rr absl, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    testl_rr absl, r0, r1, 0x80000000, F_ZNCV, 0x80000000, F_ZNCV
    testl_rr absl, r0, r1, 0xffffffff80000000, F_ZNCV, 0x80000000, F_ZNCV
    testl_rr absl, r0, r1, 0x100000000, F_ZNCV, 0x100000000, F_ZNCV
    testl_rr absl, r0, r1, 0xffffffff00000000, F_ZNCV, 0x100000000, F_ZNCV
    testl_rr absl, r0, r1, 0x100000001, F_ZNCV, 0x100000001, F_ZNCV
    testl_rr absl, r0, r1, 0xfffffffeffffffff, F_ZNCV, 0x100000001, F_ZNCV
    testl_rr absl, r1, r1, 0xfffffffffffffffb, F_ZNCV, 5, F_ZNCV
    testl_rr absl, r13, r14, 0xffffffffffffff9c, F_ZNCV, 100, F_ZNCV

    /* absl b, u6 */
    testl_ri absl, r0, 63, F_ZNCV, 63, F_ZNCV
    testl_ri absl, r0, 0, F_ZNCV, 0, F_ZNCV
    testl_ri absl, r0, 1, F_ZNCV, 1, F_ZNCV

    /* absl b, limm: from 0x80000000 up the limm is zero-extended */
    testl_ri absl, r0, 0x80000000, F_ZNCV, 0x80000000, F_ZNCV
    testl_ri absl, r0, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    testl_ri absl, r0, 0x12345678, F_ZNCV, 0x12345678, F_ZNCV

    /* absl b, limm: negative values are sign-extended */
    testl_ri absl, r0, -100000, F_ZNCV, 0x186a0, F_ZNCV
    testl_ri absl, r0, -0x80000000, F_ZNCV, 0x80000000, F_ZNCV
    testl_ri absl, r0, -2049, F_ZNCV, 2049, F_ZNCV

    /* absl.f */
    testl_rr absl.f, r0, r1, 5, F_ZNCV, 5, 0
    testl_rr absl.f, r0, r1, 0, F_ZNCV, 0, F_Z
    testl_rr absl.f, r0, r1, 0xffffffffffffffff, F_ZNCV, 1, F_C
    testl_rr absl.f, r0, r1, 0xfffffffffffffffb, F_ZNCV, 5, F_C
    testl_rr absl.f, r0, r1, 0x7fffffffffffffff, F_ZNCV, 0x7fffffffffffffff, 0
    testl_rr absl.f, r0, r1, 0x8000000000000001, F_ZNCV, 0x7fffffffffffffff, \
             F_C
    testl_rr absl.f, r0, r1, 0x8000000000000000, F_ZNCV, 0x8000000000000000, \
             F_N | F_C | F_V
    testl_rr absl.f, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, 0
    testl_rr absl.f, r0, r1, 0x80000000, F_ZNCV, 0x80000000, 0
    testl_rr absl.f, r0, r1, 0xffffffff80000000, F_ZNCV, 0x80000000, F_C
    testl_rr absl.f, r0, r1, 0x100000000, F_ZNCV, 0x100000000, 0
    testl_rr absl.f, r0, r1, 0xffffffff00000000, F_ZNCV, 0x100000000, F_C
    testl_rr absl.f, r0, r1, 5, 0, 5, 0
    testl_rr absl.f, r0, r1, 0, 0, 0, F_Z
    testl_rr absl.f, r0, r1, 0xffffffffffffffff, 0, 1, F_C
    testl_rr absl.f, r0, r1, 0x8000000000000000, 0, 0x8000000000000000, \
             F_N | F_C | F_V
    testl_rr absl.f, r0, r1, 0x7fffffffffffffff, 0, 0x7fffffffffffffff, 0
    testl_rr absl.f, r0, r1, 0xffffffff, 0, 0xffffffff, 0
    testl_rr absl.f, r0, r1, 0x8000000000000001, 0, 0x7fffffffffffffff, F_C
    testl_ri absl.f, r0, 63, F_ZNCV, 63, 0
    testl_ri absl.f, r0, 0, F_ZNCV, 0, F_Z
    testl_ri absl.f, r0, 0x80000000, F_ZNCV, 0x80000000, 0
    testl_ri absl.f, r0, -100000, F_ZNCV, 0x186a0, F_C
    testl_ri absl.f, r0, -0x80000000, 0, 0x80000000, F_C

    test_end
