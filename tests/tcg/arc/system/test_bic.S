/*
 * BIC and BIC_S: a = b & ~c
 */

#include "macros.inc"

    test_begin

    /* bic a, b, c */
    test_rrr bic, r0, r1, r2, 0xffffffff, 0x0000ff00, F_ZNCV, \
             0xffff00ff, F_ZNCV
    test_rrr bic, r0, r1, r2, 0x12345678, 0xffffffff, F_ZNCV, 0, F_ZNCV
    test_rrr bic, r0, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV

    /* bic a, b, u6 */
    test_rri bic, r0, r1, 0x0f, 0xff, F_ZNCV, 0xf0, F_ZNCV

    /* bic b, b, s12 */
    test_rri bic, r1, r1, 0xff, 0x12345678, F_ZNCV, 0x12345600, F_ZNCV
    test_rri bic, r1, r1, -256, 0x12345678, F_ZNCV, 0x78, F_ZNCV

    /* bic a, b, limm and bic a, limm, c */
    test_rri bic, r0, r1, 0x12345678, 0xffffffff, F_ZNCV, 0xedcba987, F_ZNCV
    test_rir bic, r0, 0x12345678, r2, 0xff, F_ZNCV, 0x12345600, F_ZNCV

    /* bic.f */
    test_rrr bic.f, r0, r1, r2, 0x0f, 0xffffffff, F_ZNCV, 0, F_Z | F_C | F_V
    test_rrr bic.f, r0, r1, r2, 0xffffffff, 0x7fffffff, F_ZNCV, \
             0x80000000, F_N | F_C | F_V
    test_rri bic.f, r0, r1, 0x0f, 0xff, F_ZNCV, 0xf0, F_C | F_V
    test_rrr bic.f, r0, r1, r2, 0xffffffff, 0x7fffffff, 0, 0x80000000, F_N

    /* bic.cc b, b, u6 */
    test_rri bic.eq, r0, r0, 0x0f, 0xff, F_Z, 0xf0, F_Z
    test_rri bic.eq, r0, r0, 0x0f, 0xff, 0, 0xff, 0

    /* bic_s b, b, c */
    test_rrr bic_s, r1, r1, r2, 0x12345678, 0xffffffff, F_ZNCV, 0, F_ZNCV
    test_rrr bic_s, r1, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr bic_s, r1, r1, r2, 0x12345678, 0xff, F_ZNCV, 0x12345600, F_ZNCV
    test_rrr bic_s, r1, r1, r2, 0xffffffff, 0x0000ff00, F_ZNCV, \
             0xffff00ff, F_ZNCV
    test_rrr bic_s, r14, r14, r15, 0xaaaaaaaa, 0x55555555, 0, 0xaaaaaaaa, 0

    test_end
