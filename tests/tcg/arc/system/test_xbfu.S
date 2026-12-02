/*
 * XBFU: a = (b >> c[4:0]) & ((2 << c[9:5]) - 1)
 */

#include "macros.inc"

    test_begin

    /* xbfu a, b, c */
    test_rrr xbfu, r0, r1, r2, 0x12345678, 0x000, F_ZNCV, 0, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x12345679, 0x000, F_ZNCV, 1, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x80000000, 0x01f, F_ZNCV, 1, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x7fffffff, 0x01f, F_ZNCV, 0, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x123456ab, 0x0e0, F_ZNCV, 0xab, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0xdeadbeef, 0x1e0, F_ZNCV, 0xbeef, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0xdeadbeef, 0x1f0, F_ZNCV, 0xdead, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x12345678, 0x0e4, F_ZNCV, 0x67, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x12345678, 0x0e8, F_ZNCV, 0x56, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x12345678, 0x0f8, F_ZNCV, 0x12, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x12345678, 0x264, F_ZNCV, 0x34567, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x12345678, 0x16c, F_ZNCV, 0x345, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0xdeadbeef, 0x3c0, F_ZNCV, 0x5eadbeef, F_ZNCV
    /* The field goes past bit 31 */
    test_rrr xbfu, r0, r1, r2, 0xdeadbeef, 0x0fe, F_ZNCV, 3, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x40000000, 0x0fe, F_ZNCV, 1, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0xdeadbeef, 0x3e1, F_ZNCV, 0x6f56df77, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0xdeadbeef, 0x3ff, F_ZNCV, 1, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x7fffffff, 0x3ff, F_ZNCV, 0, F_ZNCV
    /* The length is 32 */
    test_rrr xbfu, r0, r1, r2, 0xdeadbeef, 0x3e0, F_ZNCV, 0xdeadbeef, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0x80000001, 0x3e0, F_ZNCV, 0x80000001, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0, 0x3e0, F_ZNCV, 0, F_ZNCV
    /* Bits above c[9:0] are ignored */
    test_rrr xbfu, r0, r1, r2, 0x12345678, 0xfffffce0, F_ZNCV, 0x78, F_ZNCV
    test_rrr xbfu, r0, r1, r2, 0xdeadbeef, 0xdeadc1f0, F_ZNCV, 0xdead, F_ZNCV
    /* The destination is a source */
    test_rrr xbfu, r5, r5, r6, 0xdeadbeef, 0xe0, F_ZNCV, 0xef, F_ZNCV
    test_rrr xbfu, r6, r5, r6, 0x12345678, 0xe0, F_ZNCV, 0x78, F_ZNCV
    test_rrr xbfu, r5, r5, r5, 0xe0, 0xe0, F_ZNCV, 0xe0, F_ZNCV
    test_rrr xbfu, r5, r5, r5, 0x3e0, 0x3e0, F_ZNCV, 0x3e0, F_ZNCV
    test_rrr xbfu, r5, r5, r5, 0x1f, 0x1f, F_ZNCV, 0, F_ZNCV

    /* xbfu a, b, u6: the length is 1 or 2 */
    test_rri xbfu, r0, r1, 0, 0x12345678, F_ZNCV, 0, F_ZNCV
    test_rri xbfu, r0, r1, 0, 0x12345679, F_ZNCV, 1, F_ZNCV
    test_rri xbfu, r0, r1, 0x20, 0x12345678, F_ZNCV, 0, F_ZNCV
    test_rri xbfu, r0, r1, 0x20, 0x1234567b, F_ZNCV, 3, F_ZNCV
    test_rri xbfu, r0, r1, 31, 0x80000000, F_ZNCV, 1, F_ZNCV
    test_rri xbfu, r0, r1, 63, 0x80000000, F_ZNCV, 1, F_ZNCV

    /* xbfu b, b, s12 */
    test_rri xbfu, r1, r1, 0xe0, 0x12345678, F_ZNCV, 0x78, F_ZNCV
    test_rri xbfu, r1, r1, 0x1e8, 0xdeadbeef, F_ZNCV, 0xadbe, F_ZNCV
    test_rri xbfu, r1, r1, 2047, 0xdeadbeef, F_ZNCV, 1, F_ZNCV
    test_rri xbfu, r1, r1, -1, 0xdeadbeef, F_ZNCV, 1, F_ZNCV
    test_rri xbfu, r1, r1, -1, 0x7fffffff, F_ZNCV, 0, F_ZNCV
    test_rri xbfu, r1, r1, -32, 0xdeadbeef, F_ZNCV, 0xdeadbeef, F_ZNCV

    /* xbfu a, b, limm */
    test_rri xbfu, r0, r1, 0x264, 0x12345678, F_ZNCV, 0x34567, F_ZNCV
    test_rri xbfu, r0, r1, 0x3e0, 0xcafebabe, F_ZNCV, 0xcafebabe, F_ZNCV

    /* xbfu a, limm, c */
    test_rir xbfu, r0, 0xdeadbeef, r2, 0xe0, F_ZNCV, 0xef, F_ZNCV
    test_rir xbfu, r0, 0xdeadbeef, r2, 0x1f0, F_ZNCV, 0xdead, F_ZNCV
    test_rir xbfu, r0, 0xdeadbeef, r2, 0xfe, F_ZNCV, 3, F_ZNCV
    test_rir xbfu, r0, 0xdeadbeef, r2, 0x3e0, F_ZNCV, 0xdeadbeef, F_ZNCV

    /* xbfu.f */
    test_rrr xbfu.f, r0, r1, r2, 0, 0xe0, F_ZNCV, 0, F_ZNCV
    test_rrr xbfu.f, r0, r1, r2, 0x12345678, 0xe0, F_ZNCV, \
             0x78, F_N | F_C | F_V
    test_rrr xbfu.f, r0, r1, r2, 0xdeadbeef, 0x83, F_ZNCV, \
             0x1d, F_N | F_C | F_V
    test_rrr xbfu.f, r0, r1, r2, 0xffff0000, 0xe0, 0, 0, F_Z
    test_rrr xbfu.f, r0, r1, r2, 0x12345678, 0x3e0, F_Z, 0x12345678, 0

    /* xbfu.cc b, b, c and xbfu.cc b, b, limm */
    test_rrr xbfu.eq, r0, r0, r2, 0xdeadbeef, 0xe0, F_Z, 0xef, F_Z
    test_rrr xbfu.eq, r0, r0, r2, 0xdeadbeef, 0xe0, 0, 0xdeadbeef, 0
    test_rrr xbfu.ne, r0, r0, r2, 0x12345678, 0x1f0, 0, 0x1234, 0
    test_rrr xbfu.ne, r0, r0, r2, 0x12345678, 0x1f0, F_Z, 0x12345678, F_Z
    test_rri xbfu.eq, r0, r0, 0xe0, 0xdeadbeef, F_Z, 0xef, F_Z
    test_rri xbfu.eq, r0, r0, 0xe0, 0xdeadbeef, 0, 0xdeadbeef, 0
    test_rrr xbfu.eq.f, r0, r0, r2, 0xdeadbeef, 0xe0, 0, 0xdeadbeef, 0
    test_rrr xbfu.eq.f, r0, r0, r2, 0xdeadbeef, 0xe0, F_Z, 0xef, 0
    test_rrr xbfu.ne.f, r0, r0, r2, 0xffff0000, 0xe0, F_N | F_V, \
             0, F_Z | F_N | F_V

    test_end
