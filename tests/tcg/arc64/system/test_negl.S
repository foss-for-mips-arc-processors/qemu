/*
 * NEGL: 64-bit negation, a = -b
 */

#include "macros64.inc"

    test_begin

    /* rsubl a, b, 0 */
    testl_rri rsubl, r0, r1, 0, 10, F_ZNCV, 0xfffffffffffffff6, F_ZNCV
    testl_rri rsubl, r0, r1, 0, 0, F_ZNCV, 0, F_ZNCV
    testl_rri rsubl, r0, r1, 0, 0xffffffff, F_ZNCV, 0xffffffff00000001, \
             F_ZNCV
    testl_rri rsubl, r0, r1, 0, 0x100000000, F_ZNCV, 0xffffffff00000000, \
             F_ZNCV
    testl_rri rsubl, r0, r1, 0, 0xffffffffffffffff, F_ZNCV, 1, F_ZNCV
    testl_rri rsubl, r0, r1, 0, 0x80000000, F_ZNCV, 0xffffffff80000000, \
             F_ZNCV
    testl_rri rsubl, r0, r1, 0, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rri rsubl, r0, r1, 0, 0x123456789abcdef0, F_ZNCV, \
             0xedcba98765432110, F_ZNCV
    testl_rri rsubl, r1, r1, 0, 5, F_ZNCV, 0xfffffffffffffffb, F_ZNCV
    testl_rri rsubl, r1, r1, 0, 0xffffffff00000000, F_ZNCV, 0x100000000, \
             F_ZNCV

    /* rsubl.f: the flags of 0 - b */
    testl_rri rsubl.f, r0, r1, 0, 5, F_ZNCV, 0xfffffffffffffffb, F_N | F_C
    testl_rri rsubl.f, r0, r1, 0, 0, F_ZNCV, 0, F_Z
    testl_rri rsubl.f, r0, r1, 0, 0xffffffffffffffff, F_ZNCV, 1, F_C
    testl_rri rsubl.f, r0, r1, 0, 0x7fffffffffffffff, F_ZNCV, \
             0x8000000000000001, F_N | F_C
    testl_rri rsubl.f, r0, r1, 0, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_N | F_C | F_V
    testl_rri rsubl.f, r0, r1, 0, 0x8000000000000001, F_ZNCV, \
             0x7fffffffffffffff, F_C
    testl_rri rsubl.f, r0, r1, 0, 0x80000000, F_ZNCV, 0xffffffff80000000, \
             F_N | F_C
    testl_rri rsubl.f, r0, r1, 0, 0xffffffff, F_ZNCV, 0xffffffff00000001, \
             F_N | F_C
    testl_rri rsubl.f, r0, r1, 0, 0x100000000, F_ZNCV, 0xffffffff00000000, \
             F_N | F_C
    testl_rri rsubl.f, r0, r1, 0, 0xffffffff00000000, F_ZNCV, 0x100000000, \
             F_C
    testl_rri rsubl.f, r0, r1, 0, 0, 0, 0, F_Z
    testl_rri rsubl.f, r0, r1, 0, 0x100000000, 0, 0xffffffff00000000, \
             F_N | F_C
    testl_rri rsubl.f, r1, r1, 0, 0x8000000000000000, 0, 0x8000000000000000, \
             F_N | F_C | F_V

    /* rsubl.cc b, b, 0: the result is b when the condition is false */
    testl_rri rsubl.eq, r0, r0, 0, 0x100000000, F_Z, 0xffffffff00000000, F_Z
    testl_rri rsubl.eq, r0, r0, 0, 0x100000000, 0, 0x100000000, 0
    testl_rri rsubl.ne, r0, r0, 0, 0xffffffff, 0, 0xffffffff00000001, 0
    testl_rri rsubl.ne, r0, r0, 0, 0xffffffff, F_Z, 0xffffffff, F_Z
    testl_rri rsubl.mi, r0, r0, 0, 0x7fffffffffffffff, F_N, \
             0x8000000000000001, F_N
    testl_rri rsubl.mi, r0, r0, 0, 0x7fffffffffffffff, 0, 0x7fffffffffffffff, \
             0
    testl_rri rsubl.cs, r0, r0, 0, 0x8000000000000000, F_C, \
             0x8000000000000000, F_C
    testl_rri rsubl.cs, r0, r0, 0, 0x8000000000000000, 0, 0x8000000000000000, \
             0
    testl_rri rsubl.ne.f, r0, r0, 0, 0x8000000000000000, F_ZNCV, \
             0x8000000000000000, F_ZNCV
    testl_rri rsubl.ne.f, r0, r0, 0, 0x8000000000000000, F_Z, \
             0x8000000000000000, F_Z
    testl_rri rsubl.ne.f, r0, r0, 0, 0x8000000000000000, 0, \
             0x8000000000000000, F_N | F_C | F_V

    test_end
