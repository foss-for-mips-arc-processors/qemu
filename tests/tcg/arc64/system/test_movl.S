/*
 * MOVL, MOVL_S, MOVHL and MOVHL_S: MOVL b = c, MOVHL b = c[31:0] << 32
 */

#include "macros64.inc"

    test_begin

    /* movl b, c */
    testl_rr movl, r0, r1, 0xdeadbeefcafef00d, F_ZNCV, 0xdeadbeefcafef00d, F_ZNCV
    testl_rr movl, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr movl, r0, r1, 0xffffffffffffffff, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_rr movl, r0, r1, 0x8000000000000000, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rr movl, r0, r1, 0x0000000100000000, F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_rr movl, r0, r1, 0x00000000ffffffff, F_ZNCV, 0x00000000ffffffff, F_ZNCV
    testl_rr movl, r0, r1, 0x1122334455667788, 0, 0x1122334455667788, 0
    testl_rr movl, r1, r1, 0x1122334455667788, F_ZNCV, 0x1122334455667788, F_ZNCV

    /* movl b, u6 */
    testl_ri movl, r0, 0, F_ZNCV, 0, F_ZNCV
    testl_ri movl, r0, 5, F_ZNCV, 5, F_ZNCV
    testl_ri movl, r0, 63, F_ZNCV, 63, F_ZNCV

    /* movl b, s12: sign-extended to 64 bits */
    testl_ri movl, r0, 64, F_ZNCV, 64, F_ZNCV
    testl_ri movl, r0, 1000, F_ZNCV, 1000, F_ZNCV
    testl_ri movl, r0, 2047, F_ZNCV, 2047, F_ZNCV
    testl_ri movl, r0, -1, F_ZNCV, 0xffffffffffffffff, F_ZNCV
    testl_ri movl, r0, -2, F_ZNCV, 0xfffffffffffffffe, F_ZNCV
    testl_ri movl, r0, -64, F_ZNCV, 0xffffffffffffffc0, F_ZNCV
    testl_ri movl, r0, -100, F_ZNCV, 0xffffffffffffff9c, F_ZNCV
    testl_ri movl, r0, -2048, F_ZNCV, 0xfffffffffffff800, F_ZNCV

    /* movl b, limm: limm is zero-extended */
    testl_ri movl, r0, 2048, F_ZNCV, 2048, F_ZNCV
    testl_ri movl, r0, 0x12345678, F_ZNCV, 0x0000000012345678, F_ZNCV
    testl_ri movl, r0, 0x7fffffff, F_ZNCV, 0x000000007fffffff, F_ZNCV
    testl_ri movl, r0, 0x80000000, F_ZNCV, 0x0000000080000000, F_ZNCV
    testl_ri movl, r0, 0xdeadbeef, F_ZNCV, 0x00000000deadbeef, F_ZNCV
    testl_ri movl, r0, 0xfffff7ff, F_ZNCV, 0x00000000fffff7ff, F_ZNCV
    testl_ri movl, r0, 0xffffffff, F_ZNCV, 0x00000000ffffffff, F_ZNCV

    /* movl.f */
    testl_rr movl.f, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_Z | F_C | F_V
    testl_rr movl.f, r0, r1, 0x0000000000000001, F_ZNCV, 0x0000000000000001, F_C | F_V
    testl_rr movl.f, r0, r1, 0x8000000000000000, F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rr movl.f, r0, r1, 0xffffffffffffffff, F_ZNCV, 0xffffffffffffffff, F_N | F_C | F_V
    testl_rr movl.f, r0, r1, 0x0000000080000000, F_ZNCV, 0x0000000080000000, F_C | F_V
    testl_rr movl.f, r0, r1, 0x00000000ffffffff, F_ZNCV, 0x00000000ffffffff, F_C | F_V
    testl_rr movl.f, r0, r1, 0x0000000100000000, F_ZNCV, 0x0000000100000000, F_C | F_V
    testl_rr movl.f, r0, r1, 0xffffffff00000000, F_ZNCV, 0xffffffff00000000, F_N | F_C | F_V
    testl_rr movl.f, r0, r1, 0x8000000000000000, 0, 0x8000000000000000, F_N
    testl_rr movl.f, r0, r1, 0x0000000100000000, F_Z | F_N, 0x0000000100000000, 0
    testl_rr movl.f, r0, r1, 0x0000000000000000, F_N, 0x0000000000000000, F_Z
    testl_ri movl.f, r0, 0, F_ZNCV, 0, F_Z | F_C | F_V
    testl_ri movl.f, r0, 5, F_ZNCV, 5, F_C | F_V
    testl_ri movl.f, r0, -1, F_ZNCV, 0xffffffffffffffff, F_N | F_C | F_V
    testl_ri movl.f, r0, -2048, F_V, 0xfffffffffffff800, F_N | F_V
    testl_ri movl.f, r0, 0x80000000, F_ZNCV, 0x0000000080000000, F_C | F_V
    testl_ri movl.f, r0, 0xffffffff, F_C, 0x00000000ffffffff, F_C
    testl_ri movl.f, r0, 0x12345678, F_Z, 0x0000000012345678, 0

    /* movl.cc b, c, movl.cc b, u6 and movl.cc b, limm */
    testl_rr movl.eq, r0, r1, 0x1122334455667788, F_Z, 0x1122334455667788, F_Z
    testl_rr movl.eq, r0, r1, 0x1122334455667788, 0, POISON64, 0
    testl_rr movl.ne, r0, r1, 0x1122334455667788, 0, 0x1122334455667788, 0
    testl_rr movl.ne, r0, r1, 0x1122334455667788, F_Z, POISON64, F_Z
    testl_rr movl.cc, r0, r1, 0x8000000000000000, 0, 0x8000000000000000, 0
    testl_rr movl.cc, r0, r1, 0x8000000000000000, F_C, POISON64, F_C
    testl_rr movl.eq, r1, r1, 0x1122334455667788, F_Z, 0x1122334455667788, F_Z
    testl_rr movl.eq, r1, r1, 0x1122334455667788, 0, 0x1122334455667788, 0
    testl_ri movl.eq, r0, 5, F_Z, 5, F_Z
    testl_ri movl.eq, r0, 5, 0, POISON64, 0
    testl_ri movl.ne, r0, 63, 0, 63, 0
    testl_ri movl.ne, r0, 63, F_Z, POISON64, F_Z
    testl_ri movl.mi, r0, 0x80000000, F_N, 0x0000000080000000, F_N
    testl_ri movl.mi, r0, 0x80000000, 0, POISON64, 0
    testl_ri movl.cs, r0, 0xdeadbeef, F_C, 0x00000000deadbeef, F_C
    testl_ri movl.cs, r0, 0xdeadbeef, 0, POISON64, 0
    testl_ri movl.vs, r0, 0x12345678, F_V, 0x0000000012345678, F_V
    testl_ri movl.vs, r0, 0x12345678, F_Z | F_N | F_C, POISON64, F_Z | F_N | F_C
    testl_ri movl.ge, r0, 42, 0, 42, 0
    testl_ri movl.ge, r0, 42, F_N, POISON64, F_N
    testl_ri movl.eq.f, r0, 0x80000000, F_Z, 0x0000000080000000, 0
    testl_ri movl.eq.f, r0, 0x80000000, 0, POISON64, 0
    testl_rr movl.eq.f, r0, r1, 0x8000000000000000, F_Z, 0x8000000000000000, F_N
    testl_rr movl.ne.f, r0, r1, 0, 0, 0, F_Z

    /* movhl b, c */
    testl_rr movhl, r0, r1, 0x0000000012345678, F_ZNCV, 0x1234567800000000, F_ZNCV
    testl_rr movhl, r0, r1, 0x00000000ffffffff, F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_rr movhl, r0, r1, 0x0000000080000000, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rr movhl, r0, r1, 0x0000000000000001, F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_rr movhl, r0, r1, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr movhl, r0, r1, 0xdeadbeefcafef00d, F_ZNCV, 0xcafef00d00000000, F_ZNCV
    testl_rr movhl, r0, r1, 0xffffffff00000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr movhl, r0, r1, 0x123456780000000f, 0, 0x0000000f00000000, 0
    testl_rr movhl, r1, r1, 0x1122334455667788, F_ZNCV, 0x5566778800000000, F_ZNCV

    /* movhl b, u6 */
    testl_ri movhl, r0, 0, F_ZNCV, 0, F_ZNCV
    testl_ri movhl, r0, 1, F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_ri movhl, r0, 63, F_ZNCV, 0x0000003f00000000, F_ZNCV

    /* movhl b, s12: the lower 32 bits of the sign-extended value */
    testl_ri movhl, r0, 64, 0, 0x0000004000000000, 0
    testl_ri movhl, r0, 2047, F_ZNCV, 0x000007ff00000000, F_ZNCV
    testl_ri movhl, r0, -1, F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_ri movhl, r0, -4, F_ZNCV, 0xfffffffc00000000, F_ZNCV
    testl_ri movhl, r0, -2048, F_ZNCV, 0xfffff80000000000, F_ZNCV

    /* movhl b, limm */
    testl_ri movhl, r0, 0x12345678, F_ZNCV, 0x1234567800000000, F_ZNCV
    testl_ri movhl, r0, 0x80000000, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_ri movhl, r0, 0xffffffff, F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_ri movhl, r0, 0xdeadbeef, 0, 0xdeadbeef00000000, 0

    /* movhl.cc b, c, movhl.cc b, u6 and movhl.cc b, limm */
    testl_rr movhl.eq, r0, r1, 0x12345678, F_Z, 0x1234567800000000, F_Z
    testl_rr movhl.eq, r0, r1, 0x12345678, 0, POISON64, 0
    testl_rr movhl.ne, r0, r1, 0x12345678, 0, 0x1234567800000000, 0
    testl_rr movhl.ne, r0, r1, 0x12345678, F_Z, POISON64, F_Z
    testl_rr movhl.mi, r0, r1, 0xcafef00d, F_N, 0xcafef00d00000000, F_N
    testl_rr movhl.mi, r0, r1, 0xcafef00d, 0, POISON64, 0
    testl_ri movhl.eq, r0, 5, F_Z, 0x0000000500000000, F_Z
    testl_ri movhl.eq, r0, 5, 0, POISON64, 0
    testl_ri movhl.cs, r0, 0xdeadbeef, F_C, 0xdeadbeef00000000, F_C
    testl_ri movhl.cs, r0, 0xdeadbeef, F_Z | F_N | F_V, POISON64, F_Z | F_N | F_V
    testl_ri movhl.vc, r0, 0x80000000, 0, 0x8000000000000000, 0
    testl_ri movhl.vc, r0, 0x80000000, F_V, POISON64, F_V

    /* movl_s g, h */
    testl_rr movl_s, r0, r1, 0xdeadbeefcafef00d, F_ZNCV, 0xdeadbeefcafef00d, F_ZNCV
    testl_rr movl_s, r17, r5, 0x8000000000000000, F_ZNCV, 0x8000000000000000, F_ZNCV
    testl_rr movl_s, r25, r13, 0x0000000100000000, 0, 0x0000000100000000, 0
    testl_rr movl_s, r13, r21, 0x0000000000000000, F_ZNCV, 0x0000000000000000, F_ZNCV
    testl_rr movl_s, r5, r5, 0x1122334455667788, F_ZNCV, 0x1122334455667788, F_ZNCV

    /* movl_s g, limm: limm is zero-extended */
    testl_ri movl_s, r1, 0x12345678, F_ZNCV, 0x0000000012345678, F_ZNCV
    testl_ri movl_s, r17, 0x80000000, F_ZNCV, 0x0000000080000000, F_ZNCV
    testl_ri movl_s, r1, 0xffffffff, 0, 0x00000000ffffffff, 0
    testl_ri movl_s, r13, 0x100, F_ZNCV, 0x0000000000000100, F_ZNCV

    /* movl_s b, u8 */
    testl_ri movl_s, r0, 0, F_ZNCV, 0, F_ZNCV
    testl_ri movl_s, r1, 5, F_ZNCV, 5, F_ZNCV
    testl_ri movl_s, r2, 127, F_ZNCV, 127, F_ZNCV
    testl_ri movl_s, r3, 128, F_ZNCV, 128, F_ZNCV
    testl_ri movl_s, r12, 255, 0, 255, 0
    testl_ri movl_s, r15, 255, F_ZNCV, 255, F_ZNCV

    /* movhl_s h, limm */
    testl_ri movhl_s, r1, 0x87654321, F_ZNCV, 0x8765432100000000, F_ZNCV
    testl_ri movhl_s, r0, 0x1, F_ZNCV, 0x0000000100000000, F_ZNCV
    testl_ri movhl_s, r17, 0x12345678, 0, 0x1234567800000000, 0
    testl_ri movhl_s, r25, 0xffffffff, F_ZNCV, 0xffffffff00000000, F_ZNCV
    testl_ri movhl_s, r13, 0, F_ZNCV, 0, F_ZNCV

    test_end
