/*
 * SEXH and SEXH_S: a = sign extended b[15:0]
 */

#include "macros.inc"

    test_begin

    /* sexh b, c */
    test_rr sexh, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr sexh, r0, r1, 0x7fff, F_ZNCV, 0x7fff, F_ZNCV
    test_rr sexh, r0, r1, 0x8000, F_ZNCV, 0xffff8000, F_ZNCV
    test_rr sexh, r0, r1, 0xffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr sexh, r0, r1, 0x12345678, F_ZNCV, 0x5678, F_ZNCV
    test_rr sexh, r0, r1, 0xcafebabe, F_ZNCV, 0xffffbabe, F_ZNCV
    test_rr sexh, r1, r1, 0x12348000, F_ZNCV, 0xffff8000, F_ZNCV

    /* sexh b, u6 and sexh b, limm */
    test_ri sexh, r0, 0x3f, F_ZNCV, 0x3f, F_ZNCV
    test_ri sexh, r0, 0x8000, F_ZNCV, 0xffff8000, F_ZNCV
    test_ri sexh, r0, 0x12345678, F_ZNCV, 0x5678, F_ZNCV
    test_ri sexh, r0, 0x12348000, F_ZNCV, 0xffff8000, F_ZNCV

    /* sexh.f */
    test_rr sexh.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr sexh.f, r0, r1, 0x7fff, F_ZNCV, 0x7fff, F_C | F_V
    test_rr sexh.f, r0, r1, 0x8000, F_ZNCV, 0xffff8000, F_N | F_C | F_V
    test_rr sexh.f, r0, r1, 0x12340000, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr sexh.f, r1, r1, 0x12348000, F_ZNCV, 0xffff8000, F_N | F_C | F_V
    test_rr sexh.f, r0, r1, 0x8000, 0, 0xffff8000, F_N

    /* sexh_s b, c */
    test_rr sexh_s, r1, r2, 0x12348000, F_ZNCV, 0xffff8000, F_ZNCV
    test_rr sexh_s, r1, r2, 0x7fff, F_ZNCV, 0x7fff, F_ZNCV
    test_rr sexh_s, r1, r2, 0, F_ZNCV, 0, F_ZNCV
    test_rr sexh_s, r1, r2, 0xcafebabe, 0, 0xffffbabe, 0
    test_rr sexh_s, r3, r3, 0x12348888, F_ZNCV, 0xffff8888, F_ZNCV
    test_rr sexh_s, r13, r12, 0xf123, F_ZNCV, 0xfffff123, F_ZNCV

    test_end
