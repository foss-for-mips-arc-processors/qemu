/*
 * ROR: b = (c >> 1) | (c << 31), and a = b rotated right by c & 31
 */

#include "macros.inc"

    test_begin

    /* ror b, c */
    test_rr ror, r0, r1, 0, F_ZNCV, 0, F_ZNCV
    test_rr ror, r0, r1, 1, F_ZNCV, 0x80000000, F_ZNCV
    test_rr ror, r0, r1, 2, F_ZNCV, 1, F_ZNCV
    test_rr ror, r0, r1, 3, F_ZNCV, 0x80000001, F_ZNCV
    test_rr ror, r0, r1, 0x12345678, F_ZNCV, 0x091a2b3c, F_ZNCV
    test_rr ror, r0, r1, 0x12345679, F_ZNCV, 0x891a2b3c, F_ZNCV
    test_rr ror, r0, r1, 0x80000000, F_ZNCV, 0x40000000, F_ZNCV
    test_rr ror, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_ZNCV
    test_rr ror, r0, r1, 0x55555555, F_ZNCV, 0xaaaaaaaa, F_ZNCV
    test_rr ror, r0, r1, 0xaaaaaaaa, F_ZNCV, 0x55555555, F_ZNCV
    test_rr ror, r0, r1, 0x12345679, 0, 0x891a2b3c, 0
    test_rr ror, r1, r1, 0x12345678, F_ZNCV, 0x091a2b3c, F_ZNCV
    test_rr ror, r1, r1, 0x80000001, F_ZNCV, 0xc0000000, F_ZNCV

    /* ror b, u6 */
    test_ri ror, r0, 0, F_ZNCV, 0, F_ZNCV
    test_ri ror, r0, 1, F_ZNCV, 0x80000000, F_ZNCV
    test_ri ror, r0, 2, F_ZNCV, 1, F_ZNCV
    test_ri ror, r0, 4, F_ZNCV, 2, F_ZNCV
    test_ri ror, r0, 0x3e, F_ZNCV, 0x1f, F_ZNCV
    test_ri ror, r0, 0x3f, F_ZNCV, 0x8000001f, F_ZNCV

    /* ror b, limm */
    test_ri ror, r0, 0x12345678, F_ZNCV, 0x091a2b3c, F_ZNCV
    test_ri ror, r0, 0x80000001, F_ZNCV, 0xc0000000, F_ZNCV
    test_ri ror, r0, 0xfffffffe, F_ZNCV, 0x7fffffff, F_ZNCV
    test_ri ror, r0, 0xcafebabe, F_ZNCV, 0x657f5d5f, F_ZNCV

    /* ror.f b, c */
    test_rr ror.f, r0, r1, 0, F_ZNCV, 0, F_Z | F_V
    test_rr ror.f, r0, r1, 1, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rr ror.f, r0, r1, 2, F_ZNCV, 1, F_V
    test_rr ror.f, r0, r1, 3, F_ZNCV, 0x80000001, F_N | F_C | F_V
    test_rr ror.f, r0, r1, 0x80000000, F_ZNCV, 0x40000000, F_V
    test_rr ror.f, r0, r1, 0xfffffffe, F_ZNCV, 0x7fffffff, F_V
    test_rr ror.f, r0, r1, 0xffffffff, F_ZNCV, 0xffffffff, F_N | F_C | F_V
    test_rr ror.f, r0, r1, 1, 0, 0x80000000, F_N | F_C
    test_ri ror.f, r0, 0, F_ZNCV, 0, F_Z | F_V
    test_ri ror.f, r0, 1, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_ri ror.f, r0, 0x3e, F_ZNCV, 0x1f, F_V
    test_ri ror.f, r0, 0x3f, F_ZNCV, 0x8000001f, F_N | F_C | F_V
    test_ri ror.f, r0, 0x80000000, F_ZNCV, 0x40000000, F_V
    test_ri ror.f, r0, 0x80000001, F_ZNCV, 0xc0000000, F_N | F_C | F_V

    /* ror a, b, c */
    test_rrr ror, r0, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x12345678, 1, F_ZNCV, 0x091a2b3c, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x12345679, 1, F_ZNCV, 0x891a2b3c, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x12345678, 4, F_ZNCV, 0x81234567, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x12345678, 8, F_ZNCV, 0x78123456, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x12345678, 16, F_ZNCV, 0x56781234, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x12345678, 31, F_ZNCV, 0x2468acf0, F_ZNCV
    test_rrr ror, r0, r1, r2, 0xffffffff, 5, F_ZNCV, 0xffffffff, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x55555555, 1, F_ZNCV, 0xaaaaaaaa, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x55555555, 2, F_ZNCV, 0x55555555, F_ZNCV
    /* Only c & 31 is used */
    test_rrr ror, r0, r1, r2, 0x12345678, 32, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x12345678, 33, F_ZNCV, 0x091a2b3c, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x12345678, 64, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr ror, r0, r1, r2, 0x12345678, 0xffffffff, F_ZNCV, \
             0x2468acf0, F_ZNCV
    test_rrr ror, r0, r1, r2, 0xcafebabe, 0x80, F_ZNCV, 0xcafebabe, F_ZNCV
    /* The destination is a source */
    test_rrr ror, r5, r5, r6, 0x12345678, 4, F_ZNCV, 0x81234567, F_ZNCV
    test_rrr ror, r6, r5, r6, 0x12345678, 4, F_ZNCV, 0x81234567, F_ZNCV
    test_rrr ror, r5, r5, r5, 4, 4, F_ZNCV, 0x40000000, F_ZNCV
    test_rrr ror, r5, r5, r5, 33, 33, F_ZNCV, 0x80000010, F_ZNCV
    test_rrr ror, r5, r5, r5, 0xfffffffe, 0xfffffffe, F_ZNCV, \
             0xfffffffb, F_ZNCV

    /* ror a, b, u6 */
    test_rri ror, r0, r1, 0, 0xcafebabe, F_ZNCV, 0xcafebabe, F_ZNCV
    test_rri ror, r0, r1, 4, 0xcafebabe, F_ZNCV, 0xecafebab, F_ZNCV
    test_rri ror, r0, r1, 16, 0xcafebabe, F_ZNCV, 0xbabecafe, F_ZNCV
    test_rri ror, r0, r1, 63, 0x12345678, F_ZNCV, 0x2468acf0, F_ZNCV

    /* ror b, b, s12 */
    test_rri ror, r1, r1, 100, 0xcafebabe, F_ZNCV, 0xecafebab, F_ZNCV
    test_rri ror, r1, r1, 2047, 0x12345678, F_ZNCV, 0x2468acf0, F_ZNCV
    test_rri ror, r1, r1, -1, 0x12345678, F_ZNCV, 0x2468acf0, F_ZNCV

    /* ror a, b, limm and ror a, limm, c */
    test_rri ror, r0, r1, 0xfffffffe, 0xcafebabe, F_ZNCV, 0x2bfaeafb, F_ZNCV
    test_rir ror, r0, 0x12345678, r2, 4, F_ZNCV, 0x81234567, F_ZNCV
    test_rir ror, r0, 0xcafebabe, r2, 1, F_ZNCV, 0x657f5d5f, F_ZNCV

    /* ror.f a, b, c */
    test_rrr ror.f, r0, r1, r2, 0, 0, F_ZNCV, 0, F_Z | F_V
    test_rrr ror.f, r0, r1, r2, 0, 5, F_ZNCV, 0, F_Z | F_V
    test_rrr ror.f, r0, r1, r2, 1, 1, F_ZNCV, 0x80000000, F_N | F_C | F_V
    test_rrr ror.f, r0, r1, r2, 0x80000000, 1, F_ZNCV, 0x40000000, F_V
    test_rrr ror.f, r0, r1, r2, 0xffffffff, 0, F_ZNCV, 0xffffffff, F_N | F_V
    test_rrr ror.f, r0, r1, r2, 0x12345678, 8, F_ZNCV, 0x78123456, F_V
    test_rrr ror.f, r0, r1, r2, 0xff, 8, F_ZNCV, 0xff000000, \
             F_N | F_C | F_V
    test_rrr ror.f, r0, r1, r2, 0xffffffff, 4, F_ZNCV, 0xffffffff, \
             F_N | F_C | F_V
    test_rrr ror.f, r0, r1, r2, 0xc0000000, 2, F_ZNCV, 0x30000000, F_V
    test_rrr ror.f, r0, r1, r2, 0xc0000003, 2, F_ZNCV, 0xf0000000, \
             F_N | F_C | F_V
    test_rrr ror.f, r0, r1, r2, 0xfffffffe, 8, F_ZNCV, 0xfeffffff, \
             F_N | F_C | F_V
    test_rrr ror.f, r0, r1, r2, 0xffffffff, 31, F_ZNCV, 0xffffffff, \
             F_N | F_C | F_V
    test_rrr ror.f, r0, r1, r2, 0x80000001, 31, F_ZNCV, 3, F_V
    test_rrr ror.f, r0, r1, r2, 0x40000001, 31, F_ZNCV, 0x80000002, \
             F_N | F_C | F_V
    /* c & 31 is 0, so C is cleared */
    test_rrr ror.f, r0, r1, r2, 0xffffffff, 32, F_ZNCV, 0xffffffff, F_N | F_V
    test_rrr ror.f, r0, r1, r2, 0xcafebabe, 64, F_ZNCV, 0xcafebabe, F_N | F_V
    test_rrr ror.f, r8, r8, r9, 0x80000000, 1, F_ZNCV, 0x40000000, F_V
    test_rrr ror.f, r0, r1, r2, 1, 1, 0, 0x80000000, F_N | F_C
    test_rri ror.f, r0, r1, 4, 0xffffffff, F_ZNCV, 0xffffffff, \
             F_N | F_C | F_V
    test_rri ror.f, r0, r1, 2, 0xc0000000, F_ZNCV, 0x30000000, F_V
    test_rir ror.f, r0, 0xffffffff, r2, 4, F_ZNCV, 0xffffffff, \
             F_N | F_C | F_V

    /* ror.cc b, b, c and ror.cc b, b, u6 */
    test_rrr ror.eq, r1, r1, r2, 0x12345678, 4, F_Z, 0x81234567, F_Z
    test_rrr ror.eq, r1, r1, r2, 0x12345678, 4, 0, 0x12345678, 0
    test_rrr ror.ne, r1, r1, r2, 0x80000000, 1, 0, 0x40000000, 0
    test_rrr ror.ne, r1, r1, r2, 0x80000000, 1, F_Z, 0x80000000, F_Z
    test_rri ror.eq, r1, r1, 4, 0x12345678, F_Z, 0x81234567, F_Z
    test_rri ror.eq, r1, r1, 4, 0x12345678, 0, 0x12345678, 0
    test_rrr ror.eq.f, r1, r1, r2, 0xffffffff, 4, 0, 0xffffffff, 0
    test_rrr ror.eq.f, r1, r1, r2, 0xffffffff, 4, F_Z, 0xffffffff, F_N | F_C

    test_end
