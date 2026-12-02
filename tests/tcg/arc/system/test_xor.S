/*
 * XOR and XOR_S: a = b ^ c
 */

#include "macros.inc"

    test_begin

    /* xor a, b, c */
    test_rrr xor, r0, r1, r2, 0xff00ff00, 0x00ff00ff, F_ZNCV, \
             0xffffffff, F_ZNCV
    test_rrr xor, r0, r1, r1, 0x12345678, 0x12345678, F_ZNCV, 0, F_ZNCV
    test_rrr xor, r0, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV

    /* xor a, b, u6 */
    test_rri xor, r0, r1, 0x3f, 0x10, F_ZNCV, 0x2f, F_ZNCV

    /* xor b, b, s12 */
    test_rri xor, r1, r1, 0x7ff, 0xff, F_ZNCV, 0x700, F_ZNCV
    test_rri xor, r1, r1, -1, 0x12345678, F_ZNCV, 0xedcba987, F_ZNCV

    /* xor a, b, limm and xor a, limm, c */
    test_rri xor, r0, r1, 0xffffffff, 0x12345678, F_ZNCV, 0xedcba987, F_ZNCV
    test_rri xor, r0, r1, 0xaaaaaaaa, 0x12345678, F_ZNCV, 0xb89efcd2, F_ZNCV
    test_rir xor, r0, 0x12345678, r2, 0, F_ZNCV, 0x12345678, F_ZNCV

    /* xor.f */
    test_rrr xor.f, r0, r1, r1, 0x12345678, 0x12345678, F_ZNCV, \
             0, F_Z | F_C | F_V
    test_rri xor.f, r0, r1, 0x80000000, 0, F_ZNCV, \
             0x80000000, F_N | F_C | F_V
    test_rri xor.f, r0, r1, 0xaa, 0xff, F_ZNCV, 0x55, F_C | F_V
    test_rri xor.f, r0, r1, 0x80000000, 0, 0, 0x80000000, F_N

    /* xor.cc b, b, u6 */
    test_rri xor.eq, r0, r0, 0x2a, 0xff, F_Z, 0xd5, F_Z
    test_rri xor.eq, r0, r0, 0x2a, 0xff, 0, 0xff, 0

    /* xor_s b, b, c */
    test_rrr xor_s, r1, r1, r2, 0xdeadbeef, 0xdeadbeef, F_ZNCV, 0, F_ZNCV
    test_rrr xor_s, r1, r1, r2, 0x12345678, 0, F_ZNCV, 0x12345678, F_ZNCV
    test_rrr xor_s, r1, r1, r2, 0x12345678, 0xffffffff, F_ZNCV, \
             0xedcba987, F_ZNCV
    test_rrr xor_s, r12, r12, r13, 0xff00ff00, 0x00ff00ff, 0, 0xffffffff, 0

    test_end
