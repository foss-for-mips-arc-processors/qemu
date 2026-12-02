/*
 * SEXWL: a = sign extended b[31:0] to 64 bits
 */

#include "macros64.inc"

    test_begin

    /* sexwl b, c */
    testl_rr sexwl, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0x000000007fffffff, F_ZNCV, 0x000000007fffffff, F_ZNCV
    testl_rr sexwl, r0, r1, 0x0000000080000000, F_ZNCV, 0xffffffff80000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0x00000000ffffffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr sexwl, r0, r1, 0x0000000100000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0x000000017fffffff, F_ZNCV, 0x000000007fffffff, F_ZNCV
    testl_rr sexwl, r0, r1, 0x0000000180000000, F_ZNCV, 0xffffffff80000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0x0000000012345678, F_ZNCV, 0x0000000012345678, F_ZNCV
    testl_rr sexwl, r0, r1, 0x00000000cafebabe, F_ZNCV, 0xffffffffcafebabe, F_ZNCV
    testl_rr sexwl, r0, r1, 0x00000000ffffffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr sexwl, r0, r1, 0xffffffff7fffffff, F_ZNCV, 0x000000007fffffff, F_ZNCV
    testl_rr sexwl, r0, r1, 0xffffffff80000000, F_ZNCV, 0xffffffff80000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0xffffffff00000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0x1234567880000000, F_ZNCV, 0xffffffff80000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0x123456787fffffff, F_ZNCV, 0x000000007fffffff, F_ZNCV
    testl_rr sexwl, r0, r1, 0x8000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0xffffffffffffffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr sexwl, r0, r1, 0x0000000100000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0x7fffffff00000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr sexwl, r0, r1, 0xdeadbeefcafef00d, F_ZNCV, 0xffffffffcafef00d, F_ZNCV
    testl_rr sexwl, r0, r1, 0x000000000000ffff, F_ZNCV, 0x000000000000ffff, F_ZNCV
    testl_rr sexwl, r0, r1, 0x0000000000008000, F_ZNCV, 0x0000000000008000, F_ZNCV
    testl_rr sexwl, r1, r1, 0x1234567880000000, F_ZNCV, 0xffffffff80000000, F_ZNCV
    testl_rr sexwl, r1, r1, 0xffffffff7fffffff, F_ZNCV, 0x000000007fffffff, F_ZNCV

    /* sexwl b, u6 */
    testl_ri sexwl, r0, 0x0, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_ri sexwl, r0, 0x1, F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_ri sexwl, r0, 0x3f, F_ZNCV, 0x000000000000003f, F_ZNCV

    /* sexwl b, limm */
    testl_ri sexwl, r0, 0x7fffffff, F_ZNCV, 0x000000007fffffff, F_ZNCV
    testl_ri sexwl, r0, 0x80000000, F_ZNCV, 0xffffffff80000000, F_ZNCV
    testl_ri sexwl, r0, 0xffffffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_ri sexwl, r0, 0x12345678, F_ZNCV, 0x0000000012345678, F_ZNCV
    testl_ri sexwl, r0, 0xcafebabe, F_ZNCV, 0xffffffffcafebabe, F_ZNCV
    testl_ri sexwl, r0, 0x1, F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_ri sexwl, r0, 0xfffffffe, F_ZNCV, 0xfffffffffffffffe, F_ZNCV

    /* sexwl.f */
    testl_rr sexwl.f, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexwl.f, r0, r1, 0x000000007fffffff, F_ZNCV, 0x000000007fffffff, F_C | F_V
    testl_rr sexwl.f, r0, r1, 0x0000000080000000, F_ZNCV, 0xffffffff80000000, F_N | F_C | F_V
    testl_rr sexwl.f, r0, r1, 0x00000000ffffffff, F_ZNCV, 0xffffffffffffffff, F_N | F_C | F_V
    testl_rr sexwl.f, r0, r1, 0x0000000100000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexwl.f, r0, r1, 0x1234567800000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexwl.f, r0, r1, 0x123456787fffffff, F_ZNCV, 0x000000007fffffff, F_C | F_V
    testl_rr sexwl.f, r0, r1, 0x8000000000000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr sexwl.f, r0, r1, 0x0000000080000000, 0, 0xffffffff80000000, F_N
    testl_rr sexwl.f, r0, r1, 0x000000007fffffff, F_Z | F_N, 0x000000007fffffff, 0
    testl_rr sexwl.f, r0, r1, 0x0000000000000000, F_C | F_V, 0x0000000000000000, F_Z | F_C | F_V
    testl_ri sexwl.f, r0, 0x0, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_ri sexwl.f, r0, 0x80000000, F_ZNCV, 0xffffffff80000000, F_N | F_C | F_V
    testl_ri sexwl.f, r0, 0xcafebabe, F_C, 0xffffffffcafebabe, F_N | F_C
    testl_ri sexwl.f, r0, 0x12345678, F_V, 0x0000000012345678, F_V
    testl_ri sexwl.f, r0, 0x7fffffff, 0, 0x000000007fffffff, 0
    testl_ri sexwl.f, r0, 0xffffffff, 0, 0xffffffffffffffff, F_N

    test_end
