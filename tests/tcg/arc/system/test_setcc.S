/*
 * SETEQ, SETNE, SETLT, SETGE, SETLO, SETHS, SETLE, SETGT:
 * a = (b cc c) ? 1 : 0
 */

#include "macros.inc"

    test_begin

/* GAS does not recognize these instructions for ARC EM */
#ifndef __ARCEM__

    /* ===== SETEQ: a = (b == c) ? 1 : 0 ===== */
    /* seteq a, b, c */
    test_rrr seteq, r0, r1, r2, 5, 5, F_ZNCV, 1, F_ZNCV
    test_rrr seteq, r0, r1, r2, 5, 6, F_ZNCV, 0, F_ZNCV
    test_rrr seteq, r0, r1, r2, 0, 0, F_ZNCV, 1, F_ZNCV
    test_rrr seteq, r0, r1, r2, -1, -1, F_ZNCV, 1, F_ZNCV
    test_rrr seteq, r0, r1, r2, 0, -1, F_ZNCV, 0, F_ZNCV
    test_rrr seteq, r0, r1, r2, 5, 5, F_N | F_C, 1, F_N | F_C
    test_rrr seteq, r1, r1, r2, 7, 7, F_ZNCV, 1, F_ZNCV
    test_rrr seteq, r1, r1, r2, 7, 8, F_ZNCV, 0, F_ZNCV
    test_rrr seteq, r1, r1, r1, 9, 9, F_ZNCV, 1, F_ZNCV

    /* seteq a, b, u6 */
    test_rri seteq, r0, r1, 5, 5, F_ZNCV, 1, F_ZNCV
    test_rri seteq, r0, r1, 6, 5, F_ZNCV, 0, F_ZNCV

    /* seteq b, b, s12 */
    test_rri seteq, r1, r1, 100, 100, F_ZNCV, 1, F_ZNCV
    test_rri seteq, r1, r1, 101, 100, F_ZNCV, 0, F_ZNCV
    test_rri seteq, r1, r1, -2048, -2048, F_ZNCV, 1, F_ZNCV
    test_rri seteq, r1, r1, 2047, 2047, F_ZNCV, 1, F_ZNCV

    /* seteq a, b, limm */
    test_rri seteq, r0, r1, 0x12345678, 0x12345678, F_ZNCV, 1, F_ZNCV
    test_rri seteq, r0, r1, 0x12345679, 0x12345678, F_ZNCV, 0, F_ZNCV

    /* seteq.f */
    test_rrr seteq.f, r0, r1, r2, 5, 5, F_ZNCV, 1, F_Z
    test_rrr seteq.f, r0, r1, r2, 5, 10, F_ZNCV, 0, F_N | F_C
    test_rri seteq.f, r0, r1, 5, 5, F_ZNCV, 1, F_Z
    test_rri seteq.f, r0, r1, 0x12345678, 0x12345678, F_ZNCV, 1, F_Z

    /* seteq.cc b, b, c: the result is b when the condition is false */
    test_rrr seteq.eq, r0, r0, r2, 5, 10, F_Z, 0, F_Z
    test_rrr seteq.eq, r0, r0, r2, 7, 11, 0, 7, 0
    test_rri seteq.eq, r0, r0, 5, 5, F_Z, 1, F_Z
    test_rri seteq.eq, r0, r0, 5, 7, 0, 7, 0
    test_rrr seteq.al, r0, r0, r2, 100, 100, F_N | F_C, 1, F_N | F_C
    test_rrr seteq.eq.f, r0, r0, r2, 99, 100, F_N | F_V, 99, F_N | F_V
    test_rrr seteq.eq.f, r0, r0, r2, 5, 10, F_Z, 0, F_N | F_C


    /* ===== SETNE: a = (b != c) ? 1 : 0 ===== */
    /* setne a, b, c */
    test_rrr setne, r0, r1, r2, 5, 5, F_ZNCV, 0, F_ZNCV
    test_rrr setne, r0, r1, r2, 5, 6, F_ZNCV, 1, F_ZNCV
    test_rrr setne, r0, r1, r2, 0, 0, F_ZNCV, 0, F_ZNCV
    test_rrr setne, r0, r1, r2, 0x80000000, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_rrr setne, r1, r1, r1, 12, 12, F_ZNCV, 0, F_ZNCV

    /* setne a, b, u6 */
    test_rri setne, r0, r1, 5, 5, F_ZNCV, 0, F_ZNCV
    test_rri setne, r0, r1, 6, 5, F_ZNCV, 1, F_ZNCV

    /* setne b, b, s12 and setne a, b, limm */
    test_rri setne, r1, r1, -100, -100, F_ZNCV, 0, F_ZNCV
    test_rri setne, r0, r1, 0x12345678, 0x12345670, F_ZNCV, 1, F_ZNCV

    /* setne.f */
    test_rrr setne.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    test_rrr setne.f, r0, r1, r2, 1, 2, F_ZNCV, 1, F_N | F_C

    /* setne.cc b, b, c: the result is b when the condition is false */
    test_rrr setne.ne, r0, r0, r2, 3, 3, 0, 0, 0
    test_rri setne.ne, r0, r0, 10, 9, F_Z, 9, F_Z
    test_rri setne.ne, r0, r0, 10, 9, 0, 1, 0


    /* ===== SETLT: a = (b < c) ? 1 : 0, signed ===== */
    /* setlt a, b, c */
    test_rrr setlt, r0, r1, r2, 5, 10, F_ZNCV, 1, F_ZNCV
    test_rrr setlt, r0, r1, r2, 10, 5, F_ZNCV, 0, F_ZNCV
    test_rrr setlt, r0, r1, r2, -5, 3, F_ZNCV, 1, F_ZNCV
    test_rrr setlt, r0, r1, r2, 3, -5, F_ZNCV, 0, F_ZNCV
    test_rrr setlt, r0, r1, r2, -10, -5, F_ZNCV, 1, F_ZNCV
    test_rrr setlt, r0, r1, r2, -5, -5, F_ZNCV, 0, F_ZNCV
    test_rrr setlt, r0, r1, r2, 0x80000000, 0x7fffffff, F_ZNCV, 1, F_ZNCV
    test_rrr setlt, r0, r1, r2, 0x7fffffff, 0x80000000, F_ZNCV, 0, F_ZNCV
    test_rrr setlt, r0, r1, r2, 5, 10, F_N | F_V, 1, F_N | F_V

    /* setlt a, b, u6 */
    test_rri setlt, r0, r1, 10, 5, F_ZNCV, 1, F_ZNCV
    test_rri setlt, r0, r1, 3, 5, F_ZNCV, 0, F_ZNCV
    test_rri setlt, r0, r1, 63, 0, F_ZNCV, 1, F_ZNCV
    test_rri setlt, r0, r1, 0, -1, F_ZNCV, 1, F_ZNCV

    /* setlt b, b, s12 */
    test_rri setlt, r1, r1, 100, 5, F_ZNCV, 1, F_ZNCV
    test_rri setlt, r1, r1, 100, 200, F_ZNCV, 0, F_ZNCV
    test_rri setlt, r1, r1, -50, -100, F_ZNCV, 1, F_ZNCV
    test_rri setlt, r1, r1, -100, -50, F_ZNCV, 0, F_ZNCV

    /* setlt a, b, limm */
    test_rri setlt, r0, r1, 0x12345678, 0, F_ZNCV, 1, F_ZNCV
    test_rri setlt, r0, r1, 0x12345678, 0xffffffff, F_ZNCV, 1, F_ZNCV

    /* setlt.f */
    test_rrr setlt.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    test_rrr setlt.f, r0, r1, r2, 1, 2, F_ZNCV, 1, F_N | F_C
    test_rrr setlt.f, r0, r1, r2, 0x80000000, 1, F_ZNCV, 1, F_V
    test_rrr setlt.f, r0, r1, r2, 0x7fffffff, -1, F_ZNCV, \
             0, F_N | F_C | F_V
    test_rri setlt.f, r1, r1, 20, 10, F_ZNCV, 1, F_N | F_C

    /* setlt.cc b, b, c: the result is b when the condition is false */
    test_rrr setlt.gt, r0, r0, r2, 4, 10, 0, 1, 0
    test_rrr setlt.gt, r0, r0, r2, 4, 10, F_N | F_C, 4, F_N | F_C


    /* ===== SETGE: a = (b >= c) ? 1 : 0, signed ===== */
    /* setge a, b, c */
    test_rrr setge, r0, r1, r2, 5, 10, F_ZNCV, 0, F_ZNCV
    test_rrr setge, r0, r1, r2, 10, 5, F_ZNCV, 1, F_ZNCV
    test_rrr setge, r0, r1, r2, 5, 5, F_ZNCV, 1, F_ZNCV
    test_rrr setge, r0, r1, r2, -5, 3, F_ZNCV, 0, F_ZNCV
    test_rrr setge, r0, r1, r2, 0x7fffffff, 0x80000000, F_ZNCV, 1, F_ZNCV
    test_rrr setge, r0, r1, r2, 0x80000000, 0x7fffffff, F_ZNCV, 0, F_ZNCV

    /* setge a, b, u6 */
    test_rri setge, r0, r1, 3, 5, F_ZNCV, 1, F_ZNCV
    test_rri setge, r0, r1, 10, 5, F_ZNCV, 0, F_ZNCV

    /* setge b, b, s12 and setge a, b, limm */
    test_rri setge, r1, r1, -100, -50, F_ZNCV, 1, F_ZNCV
    test_rri setge, r0, r1, 0x12345678, 0x12345677, F_ZNCV, 0, F_ZNCV

    /* setge.f */
    test_rrr setge.f, r0, r1, r2, 1, 2, F_ZNCV, 0, F_N | F_C
    test_rrr setge.f, r0, r1, r2, 2, 1, F_ZNCV, 1, 0

    /* setge.cc b, b, c: the result is b when the condition is false */
    test_rrr setge.eq, r0, r0, r2, 5, 5, F_Z, 1, F_Z
    test_rrr setge.eq, r0, r0, r2, 5, 5, 0, 5, 0


    /* ===== SETLO: a = (b < c) ? 1 : 0, unsigned ===== */
    /* setlo a, b, c */
    test_rrr setlo, r0, r1, r2, 5, 10, F_ZNCV, 1, F_ZNCV
    test_rrr setlo, r0, r1, r2, 10, 5, F_ZNCV, 0, F_ZNCV
    test_rrr setlo, r0, r1, r2, 5, 5, F_ZNCV, 0, F_ZNCV
    test_rrr setlo, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 0, F_ZNCV
    test_rrr setlo, r0, r1, r2, 0, 0xffffffff, F_ZNCV, 1, F_ZNCV
    test_rrr setlo, r0, r1, r2, 0x7fffffff, 0x80000000, F_ZNCV, 1, F_ZNCV
    test_rrr setlo, r0, r1, r2, 0x80000000, 0x7fffffff, F_ZNCV, 0, F_ZNCV

    /* setlo a, b, u6 */
    test_rri setlo, r0, r1, 10, 5, F_ZNCV, 1, F_ZNCV
    test_rri setlo, r0, r1, 0, -1, F_ZNCV, 0, F_ZNCV

    /* setlo b, b, s12 and setlo a, b, limm */
    test_rri setlo, r1, r1, -1, 1000, F_ZNCV, 1, F_ZNCV
    test_rri setlo, r0, r1, 0x12345678, 0xffffffff, F_ZNCV, 0, F_ZNCV

    /* setlo.f */
    test_rrr setlo.f, r0, r1, r2, 1, 2, F_ZNCV, 1, F_N | F_C
    test_rrr setlo.f, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 0, F_N

    /* setlo.cc b, b, c: the result is b when the condition is false */
    test_rrr setlo.cs, r0, r0, r2, 1, 2, F_C, 1, F_C
    test_rrr setlo.cs, r0, r0, r2, 3, 2, 0, 3, 0


    /* ===== SETHS: a = (b >= c) ? 1 : 0, unsigned ===== */
    /* seths a, b, c */
    test_rrr seths, r0, r1, r2, 5, 10, F_ZNCV, 0, F_ZNCV
    test_rrr seths, r0, r1, r2, 10, 5, F_ZNCV, 1, F_ZNCV
    test_rrr seths, r0, r1, r2, 5, 5, F_ZNCV, 1, F_ZNCV
    test_rrr seths, r0, r1, r2, 0xffffffff, 1, F_ZNCV, 1, F_ZNCV
    test_rrr seths, r0, r1, r2, 0, 0xffffffff, F_ZNCV, 0, F_ZNCV

    /* seths a, b, u6 */
    test_rri seths, r0, r1, 10, 5, F_ZNCV, 0, F_ZNCV
    test_rri seths, r0, r1, 63, -1, F_ZNCV, 1, F_ZNCV

    /* seths b, b, s12 and seths a, b, limm */
    test_rri seths, r1, r1, -1, 1000, F_ZNCV, 0, F_ZNCV
    test_rri seths, r0, r1, 0x12345678, 0xffffffff, F_ZNCV, 1, F_ZNCV

    /* seths.f */
    test_rrr seths.f, r0, r1, r2, 1, 2, F_ZNCV, 0, F_N | F_C
    test_rrr seths.f, r0, r1, r2, 2, 2, F_ZNCV, 1, F_Z

    /* seths.cc b, b, c: the result is b when the condition is false */
    test_rrr seths.cc, r0, r0, r2, 3, 2, 0, 1, 0
    test_rrr seths.cc, r0, r0, r2, 3, 2, F_C, 3, F_C


    /* ===== SETLE: a = (b <= c) ? 1 : 0, signed ===== */
    /* setle a, b, c */
    test_rrr setle, r0, r1, r2, 5, 10, F_ZNCV, 1, F_ZNCV
    test_rrr setle, r0, r1, r2, 10, 5, F_ZNCV, 0, F_ZNCV
    test_rrr setle, r0, r1, r2, 5, 5, F_ZNCV, 1, F_ZNCV
    test_rrr setle, r0, r1, r2, -5, -5, F_ZNCV, 1, F_ZNCV
    test_rrr setle, r0, r1, r2, -4, -5, F_ZNCV, 0, F_ZNCV
    test_rrr setle, r0, r1, r2, 0x80000000, 0x7fffffff, F_ZNCV, 1, F_ZNCV
    test_rrr setle, r0, r1, r2, 0x7fffffff, 0x80000000, F_ZNCV, 0, F_ZNCV

    /* setle a, b, u6 */
    test_rri setle, r0, r1, 5, 5, F_ZNCV, 1, F_ZNCV
    test_rri setle, r0, r1, 4, 5, F_ZNCV, 0, F_ZNCV

    /* setle b, b, s12 and setle a, b, limm */
    test_rri setle, r1, r1, -100, -100, F_ZNCV, 1, F_ZNCV
    test_rri setle, r0, r1, 0x12345678, 0x12345679, F_ZNCV, 0, F_ZNCV

    /* setle.f */
    test_rrr setle.f, r0, r1, r2, 5, 5, F_ZNCV, 1, F_Z
    test_rrr setle.f, r0, r1, r2, 2, 1, F_ZNCV, 0, 0

    /* setle.cc b, b, c: the result is b when the condition is false */
    test_rrr setle.ne, r0, r0, r2, 3, 4, 0, 1, 0
    test_rrr setle.ne, r0, r0, r2, 3, 4, F_Z, 3, F_Z


    /* ===== SETGT: a = (b > c) ? 1 : 0, signed ===== */
    /* setgt a, b, c */
    test_rrr setgt, r0, r1, r2, 10, 5, F_ZNCV, 1, F_ZNCV
    test_rrr setgt, r0, r1, r2, 5, 10, F_ZNCV, 0, F_ZNCV
    test_rrr setgt, r0, r1, r2, 5, 5, F_ZNCV, 0, F_ZNCV
    test_rrr setgt, r0, r1, r2, 0, -1, F_ZNCV, 1, F_ZNCV
    test_rrr setgt, r0, r1, r2, -1, 0, F_ZNCV, 0, F_ZNCV
    test_rrr setgt, r0, r1, r2, 0x7fffffff, 0x80000000, F_ZNCV, 1, F_ZNCV

    /* setgt a, b, u6 */
    test_rri setgt, r0, r1, 4, 5, F_ZNCV, 1, F_ZNCV
    test_rri setgt, r0, r1, 0, 63, F_ZNCV, 1, F_ZNCV
    test_rri setgt, r0, r1, 63, 0, F_ZNCV, 0, F_ZNCV

    /* setgt b, b, s12 and setgt a, b, limm */
    test_rri setgt, r1, r1, -1, 0x7fffffff, F_ZNCV, 1, F_ZNCV
    test_rri setgt, r0, r1, 0x12345678, 0x12345679, F_ZNCV, 1, F_ZNCV

    /* setgt.f */
    test_rrr setgt.f, r0, r1, r2, 2, 1, F_ZNCV, 1, 0
    test_rrr setgt.f, r0, r1, r2, 0x7fffffff, -1, F_ZNCV, \
             1, F_N | F_C | F_V

    /* setgt.cc b, b, c: the result is b when the condition is false */
    test_rrr setgt.mi, r0, r0, r2, 3, 2, F_N, 1, F_N
    test_rrr setgt.mi, r0, r0, r2, 3, 2, 0, 3, 0

#endif

    test_end
