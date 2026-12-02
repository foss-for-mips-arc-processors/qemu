/*
 * EXTH and EXTH_S: a = b & 0xffff
 */

#include "macros.inc"

    test_begin

    /* exth b, c */
    test_rr exth, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr exth, r0, r1, 0x7fff, F_ZNCV, 0x7fff, F_ZNCV
    test_rr exth, r0, r1, 0x8000, F_ZNCV, 0x8000, F_ZNCV
    test_rr exth, r0, r1, 0xffff, F_ZNCV, 0xffff, F_ZNCV
    test_rr exth, r0, r1, 0x12345678, F_ZNCV, 0x5678, F_ZNCV
    test_rr exth, r0, r1, 0xcafebabe, F_ZNCV, 0xbabe, F_ZNCV
    test_rr exth, r1, r1, 0xcafebabe, F_ZNCV, 0xbabe, F_ZNCV

    /* exth b, u6 and exth b, limm */
    test_ri exth, r0, 0x3f, F_ZNCV, 0x3f, F_ZNCV
    test_ri exth, r0, 0x8000, F_ZNCV, 0x8000, F_ZNCV
    test_ri exth, r0, 0xcafebabe, F_ZNCV, 0xbabe, F_ZNCV

    /* exth.f */
    test_rr exth.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr exth.f, r0, r1, 0x8000, F_ZNCV, 0x8000, F_C | F_V
    test_rr exth.f, r0, r1, 0x12340000, F_ZNCV, 0, F_Z | F_C | F_V
    test_rr exth.f, r1, r1, 0x12348000, F_ZNCV, 0x8000, F_C | F_V
    test_ri exth.f, r0, 0x3f, F_ZNCV, 0x3f, F_C | F_V
    test_ri exth.f, r0, 0x12348000, F_ZNCV, 0x8000, F_C | F_V

    /* exth_s b, c */
    test_rr exth_s, r1, r2, 0x12348000, F_ZNCV, 0x8000, F_ZNCV
    test_rr exth_s, r1, r2, 0x7fff, F_ZNCV, 0x7fff, F_ZNCV
    test_rr exth_s, r1, r2, 0, F_ZNCV, 0, F_ZNCV
    test_rr exth_s, r1, r2, 0xcafebabe, 0, 0xbabe, 0
    test_rr exth_s, r3, r3, 0x12348888, F_ZNCV, 0x8888, F_ZNCV
    test_rr exth_s, r13, r12, 0xf123, F_ZNCV, 0xf123, F_ZNCV

    test_end
