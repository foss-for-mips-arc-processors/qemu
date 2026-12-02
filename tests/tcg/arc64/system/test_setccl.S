/*
 * SETEQL, SETNEL, SETLTL, SETGEL, SETLOL, SETHSL, SETLEL, SETGTL:
 * a = (b cc c) ? 1 : 0, as a 64-bit comparison
 */

#include "macros64.inc"

    test_begin

    /* ===== SETEQL: a = (b == c) ? 1 : 0 ===== */
    /* seteql a, b, c */
    testl_rrr seteql, r0, r1, r2, 5, 5, F_ZNCV, 1, F_ZNCV
    testl_rrr seteql, r0, r1, r2, 5, 6, F_ZNCV, 0, F_ZNCV
    testl_rrr seteql, r0, r1, r2, 0x100000007, 7, F_ZNCV, 0, F_ZNCV
    testl_rrr seteql, r0, r1, r2, 7, 0x100000007, F_ZNCV, 0, F_ZNCV
    testl_rrr seteql, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0, F_ZNCV
    testl_rrr seteql, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_ZNCV
    testl_rrr seteql, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 0, F_ZNCV
    testl_rrr seteql, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 0, F_ZNCV
    testl_rrr seteql, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, 0, F_ZNCV
    testl_rrr seteql, r1, r1, r1, 9, 9, F_ZNCV, 1, F_ZNCV

    /* seteql a, b, u6 */
    testl_rri seteql, r0, r1, 5, 5, F_ZNCV, 1, F_ZNCV
    testl_rri seteql, r0, r1, 5, 0x100000005, F_ZNCV, 0, F_ZNCV

    /* seteql b, b, s12 */
    testl_rri seteql, r1, r1, 100, 100, F_ZNCV, 1, F_ZNCV
    testl_rri seteql, r1, r1, -100, 0xffffffffffffff9c, F_ZNCV, 1, F_ZNCV

    /* seteql a, b, limm: from 0x80000000 up the limm is zero-extended */
    testl_rri seteql, r0, r1, 0x80000000, 0x80000000, F_ZNCV, 1, F_ZNCV
    testl_rri seteql, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, 0, \
             F_ZNCV

    /* seteql a, b, limm: negative values are sign-extended */
    testl_rri seteql, r0, r1, -100000, 0xfffffffffffe7960, F_ZNCV, 1, F_ZNCV
    testl_rri seteql, r0, r1, -0x80000000, 0x80000000, F_ZNCV, 0, F_ZNCV

    /* seteql a, limm, c */
    testl_rir seteql, r0, 0x80000000, r2, 0x8000000000000000, F_ZNCV, 0, \
             F_ZNCV

    /* seteql.f */
    testl_rrr seteql.f, r0, r1, r2, 5, 5, F_ZNCV, 1, F_Z
    testl_rrr seteql.f, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0, \
             F_N | F_C
    testl_rrr seteql.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_V
    testl_rrr seteql.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, 0, F_N
    testl_rri seteql.f, r0, r1, 5, 0x100000005, F_ZNCV, 0, 0

    /* seteql.cc b, b, c: the result is b when the condition is false */
    testl_rrr seteql.eq, r1, r1, r2, 0x100000007, 7, F_Z, 0, F_Z
    testl_rrr seteql.eq, r1, r1, r2, 0x100000007, 7, 0, 0x100000007, 0
    testl_rri seteql.hs, r1, r1, 50, 5, F_Z | F_N | F_V, 0, F_Z | F_N | F_V
    testl_rri seteql.hs, r1, r1, 50, 5, F_ZNCV, 5, F_ZNCV
    testl_rrr seteql.le.f, r1, r1, r2, 0x100000007, 7, F_Z, 0, 0
    testl_rrr seteql.le.f, r1, r1, r2, 0x100000007, 7, F_C, 0x100000007, F_C


    /* ===== SETNEL: a = (b != c) ? 1 : 0 ===== */
    /* setnel a, b, c */
    testl_rrr setnel, r0, r1, r2, 5, 5, F_ZNCV, 0, F_ZNCV
    testl_rrr setnel, r0, r1, r2, 5, 6, F_ZNCV, 1, F_ZNCV
    testl_rrr setnel, r0, r1, r2, 0x100000007, 7, F_ZNCV, 1, F_ZNCV
    testl_rrr setnel, r0, r1, r2, 7, 0x100000007, F_ZNCV, 1, F_ZNCV
    testl_rrr setnel, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 1, F_ZNCV
    testl_rrr setnel, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 1, F_ZNCV
    testl_rrr setnel, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 1, F_ZNCV
    testl_rrr setnel, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 1, F_ZNCV
    testl_rrr setnel, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, 1, F_ZNCV
    testl_rrr setnel, r1, r1, r1, 9, 9, F_ZNCV, 0, F_ZNCV

    /* setnel a, b, u6 */
    testl_rri setnel, r0, r1, 5, 5, F_ZNCV, 0, F_ZNCV
    testl_rri setnel, r0, r1, 5, 0x100000005, F_ZNCV, 1, F_ZNCV

    /* setnel b, b, s12 */
    testl_rri setnel, r1, r1, 100, 100, F_ZNCV, 0, F_ZNCV
    testl_rri setnel, r1, r1, -100, 0xffffffffffffff9c, F_ZNCV, 0, F_ZNCV

    /* setnel a, b, limm: from 0x80000000 up the limm is zero-extended */
    testl_rri setnel, r0, r1, 0x80000000, 0x80000000, F_ZNCV, 0, F_ZNCV
    testl_rri setnel, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, 1, \
             F_ZNCV

    /* setnel a, b, limm: negative values are sign-extended */
    testl_rri setnel, r0, r1, -100000, 0xfffffffffffe7960, F_ZNCV, 0, F_ZNCV
    testl_rri setnel, r0, r1, -0x80000000, 0x80000000, F_ZNCV, 1, F_ZNCV

    /* setnel a, limm, c */
    testl_rir setnel, r0, 0x80000000, r2, 0x8000000000000000, F_ZNCV, 1, \
             F_ZNCV

    /* setnel.f */
    testl_rrr setnel.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    testl_rrr setnel.f, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 1, \
             F_N | F_C
    testl_rrr setnel.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 1, F_V
    testl_rrr setnel.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, 1, F_N
    testl_rri setnel.f, r0, r1, 5, 0x100000005, F_ZNCV, 1, 0

    /* setnel.cc b, b, c: the result is b when the condition is false */
    testl_rrr setnel.lt, r1, r1, r2, 0x100000007, 7, F_N, 1, F_N
    testl_rrr setnel.lt, r1, r1, r2, 0x100000007, 7, 0, 0x100000007, 0
    testl_rri setnel.gt, r1, r1, 50, 5, F_N | F_C | F_V, 1, F_N | F_C | F_V
    testl_rri setnel.gt, r1, r1, 50, 5, F_C | F_V, 5, F_C | F_V
    testl_rrr setnel.mi.f, r1, r1, r2, 0x100000007, 7, F_N, 1, 0
    testl_rrr setnel.mi.f, r1, r1, r2, 0x100000007, 7, F_Z, 0x100000007, F_Z


    /* ===== SETLTL: a = (b < (signed) c) ? 1 : 0 ===== */
    /* setltl a, b, c */
    testl_rrr setltl, r0, r1, r2, 5, 5, F_ZNCV, 0, F_ZNCV
    testl_rrr setltl, r0, r1, r2, 5, 6, F_ZNCV, 1, F_ZNCV
    testl_rrr setltl, r0, r1, r2, 0x100000007, 7, F_ZNCV, 0, F_ZNCV
    testl_rrr setltl, r0, r1, r2, 7, 0x100000007, F_ZNCV, 1, F_ZNCV
    testl_rrr setltl, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 1, F_ZNCV
    testl_rrr setltl, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 1, F_ZNCV
    testl_rrr setltl, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 0, F_ZNCV
    testl_rrr setltl, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 1, F_ZNCV
    testl_rrr setltl, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, 0, F_ZNCV
    testl_rrr setltl, r1, r1, r1, 9, 9, F_ZNCV, 0, F_ZNCV

    /* setltl a, b, u6 */
    testl_rri setltl, r0, r1, 5, 5, F_ZNCV, 0, F_ZNCV
    testl_rri setltl, r0, r1, 5, 0x100000005, F_ZNCV, 0, F_ZNCV

    /* setltl b, b, s12 */
    testl_rri setltl, r1, r1, 100, 100, F_ZNCV, 0, F_ZNCV
    testl_rri setltl, r1, r1, -100, 0xffffffffffffff9c, F_ZNCV, 0, F_ZNCV

    /* setltl a, b, limm: from 0x80000000 up the limm is zero-extended */
    testl_rri setltl, r0, r1, 0x80000000, 0x80000000, F_ZNCV, 0, F_ZNCV
    testl_rri setltl, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, 1, \
             F_ZNCV

    /* setltl a, b, limm: negative values are sign-extended */
    testl_rri setltl, r0, r1, -100000, 0xfffffffffffe7960, F_ZNCV, 0, F_ZNCV
    testl_rri setltl, r0, r1, -0x80000000, 0x80000000, F_ZNCV, 0, F_ZNCV

    /* setltl a, limm, c */
    testl_rir setltl, r0, 0x80000000, r2, 0x8000000000000000, F_ZNCV, 0, \
             F_ZNCV

    /* setltl.f */
    testl_rrr setltl.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    testl_rrr setltl.f, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 1, \
             F_N | F_C
    testl_rrr setltl.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 1, F_V
    testl_rrr setltl.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, 1, F_N
    testl_rri setltl.f, r0, r1, 5, 0x100000005, F_ZNCV, 0, 0

    /* setltl.cc b, b, c: the result is b when the condition is false */
    testl_rrr setltl.ne, r1, r1, r2, 0x100000007, 7, 0, 0, 0
    testl_rrr setltl.ne, r1, r1, r2, 0x100000007, 7, F_Z, 0x100000007, F_Z
    testl_rri setltl.le, r1, r1, 50, 5, F_C | F_V, 1, F_C | F_V
    testl_rri setltl.le, r1, r1, 50, 5, F_N | F_C | F_V, 5, F_N | F_C | F_V
    testl_rrr setltl.cs.f, r1, r1, r2, 0x100000007, 7, F_C, 0, 0
    testl_rrr setltl.cs.f, r1, r1, r2, 0x100000007, 7, F_Z, 0x100000007, F_Z


    /* ===== SETGEL: a = (b >= (signed) c) ? 1 : 0 ===== */
    /* setgel a, b, c */
    testl_rrr setgel, r0, r1, r2, 5, 5, F_ZNCV, 1, F_ZNCV
    testl_rrr setgel, r0, r1, r2, 5, 6, F_ZNCV, 0, F_ZNCV
    testl_rrr setgel, r0, r1, r2, 0x100000007, 7, F_ZNCV, 1, F_ZNCV
    testl_rrr setgel, r0, r1, r2, 7, 0x100000007, F_ZNCV, 0, F_ZNCV
    testl_rrr setgel, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0, F_ZNCV
    testl_rrr setgel, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_ZNCV
    testl_rrr setgel, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 1, F_ZNCV
    testl_rrr setgel, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 0, F_ZNCV
    testl_rrr setgel, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, 1, F_ZNCV
    testl_rrr setgel, r1, r1, r1, 9, 9, F_ZNCV, 1, F_ZNCV

    /* setgel a, b, u6 */
    testl_rri setgel, r0, r1, 5, 5, F_ZNCV, 1, F_ZNCV
    testl_rri setgel, r0, r1, 5, 0x100000005, F_ZNCV, 1, F_ZNCV

    /* setgel b, b, s12 */
    testl_rri setgel, r1, r1, 100, 100, F_ZNCV, 1, F_ZNCV
    testl_rri setgel, r1, r1, -100, 0xffffffffffffff9c, F_ZNCV, 1, F_ZNCV

    /* setgel a, b, limm: from 0x80000000 up the limm is zero-extended */
    testl_rri setgel, r0, r1, 0x80000000, 0x80000000, F_ZNCV, 1, F_ZNCV
    testl_rri setgel, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, 0, \
             F_ZNCV

    /* setgel a, b, limm: negative values are sign-extended */
    testl_rri setgel, r0, r1, -100000, 0xfffffffffffe7960, F_ZNCV, 1, F_ZNCV
    testl_rri setgel, r0, r1, -0x80000000, 0x80000000, F_ZNCV, 1, F_ZNCV

    /* setgel a, limm, c */
    testl_rir setgel, r0, 0x80000000, r2, 0x8000000000000000, F_ZNCV, 1, \
             F_ZNCV

    /* setgel.f */
    testl_rrr setgel.f, r0, r1, r2, 5, 5, F_ZNCV, 1, F_Z
    testl_rrr setgel.f, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0, \
             F_N | F_C
    testl_rrr setgel.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_V
    testl_rrr setgel.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, 0, F_N
    testl_rri setgel.f, r0, r1, 5, 0x100000005, F_ZNCV, 1, 0

    /* setgel.cc b, b, c: the result is b when the condition is false */
    testl_rrr setgel.hs, r1, r1, r2, 0x100000007, 7, 0, 1, 0
    testl_rrr setgel.hs, r1, r1, r2, 0x100000007, 7, F_C, 0x100000007, F_C
    testl_rri setgel.mi, r1, r1, 50, 5, F_ZNCV, 0, F_ZNCV
    testl_rri setgel.mi, r1, r1, 50, 5, F_Z | F_C | F_V, 5, F_Z | F_C | F_V
    testl_rrr setgel.eq.f, r1, r1, r2, 0x100000007, 7, F_Z, 1, 0
    testl_rrr setgel.eq.f, r1, r1, r2, 0x100000007, 7, F_N, 0x100000007, F_N


    /* ===== SETLOL: a = (b < (unsigned) c) ? 1 : 0 ===== */
    /* setlol a, b, c */
    testl_rrr setlol, r0, r1, r2, 5, 5, F_ZNCV, 0, F_ZNCV
    testl_rrr setlol, r0, r1, r2, 5, 6, F_ZNCV, 1, F_ZNCV
    testl_rrr setlol, r0, r1, r2, 0x100000007, 7, F_ZNCV, 0, F_ZNCV
    testl_rrr setlol, r0, r1, r2, 7, 0x100000007, F_ZNCV, 1, F_ZNCV
    testl_rrr setlol, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 1, F_ZNCV
    testl_rrr setlol, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_ZNCV
    testl_rrr setlol, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 1, F_ZNCV
    testl_rrr setlol, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 0, F_ZNCV
    testl_rrr setlol, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, 1, F_ZNCV
    testl_rrr setlol, r1, r1, r1, 9, 9, F_ZNCV, 0, F_ZNCV

    /* setlol a, b, u6 */
    testl_rri setlol, r0, r1, 5, 5, F_ZNCV, 0, F_ZNCV
    testl_rri setlol, r0, r1, 5, 0x100000005, F_ZNCV, 0, F_ZNCV

    /* setlol b, b, s12 */
    testl_rri setlol, r1, r1, 100, 100, F_ZNCV, 0, F_ZNCV
    testl_rri setlol, r1, r1, -100, 0xffffffffffffff9c, F_ZNCV, 0, F_ZNCV

    /* setlol a, b, limm: from 0x80000000 up the limm is zero-extended */
    testl_rri setlol, r0, r1, 0x80000000, 0x80000000, F_ZNCV, 0, F_ZNCV
    testl_rri setlol, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, 0, \
             F_ZNCV

    /* setlol a, b, limm: negative values are sign-extended */
    testl_rri setlol, r0, r1, -100000, 0xfffffffffffe7960, F_ZNCV, 0, F_ZNCV
    testl_rri setlol, r0, r1, -0x80000000, 0x80000000, F_ZNCV, 1, F_ZNCV

    /* setlol a, limm, c */
    testl_rir setlol, r0, 0x80000000, r2, 0x8000000000000000, F_ZNCV, 1, \
             F_ZNCV

    /* setlol.f */
    testl_rrr setlol.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    testl_rrr setlol.f, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 1, \
             F_N | F_C
    testl_rrr setlol.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_V
    testl_rrr setlol.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, 0, F_N
    testl_rri setlol.f, r0, r1, 5, 0x100000005, F_ZNCV, 0, 0

    /* setlol.cc b, b, c: the result is b when the condition is false */
    testl_rrr setlol.gt, r1, r1, r2, 0x100000007, 7, 0, 0, 0
    testl_rrr setlol.gt, r1, r1, r2, 0x100000007, 7, F_Z, 0x100000007, F_Z
    testl_rri setlol.cs, r1, r1, 50, 5, F_ZNCV, 1, F_ZNCV
    testl_rri setlol.cs, r1, r1, 50, 5, F_Z | F_N | F_V, 5, F_Z | F_N | F_V
    testl_rrr setlol.lt.f, r1, r1, r2, 0x100000007, 7, F_N, 0, 0
    testl_rrr setlol.lt.f, r1, r1, r2, 0x100000007, 7, F_Z, 0x100000007, F_Z


    /* ===== SETHSL: a = (b >= (unsigned) c) ? 1 : 0 ===== */
    /* sethsl a, b, c */
    testl_rrr sethsl, r0, r1, r2, 5, 5, F_ZNCV, 1, F_ZNCV
    testl_rrr sethsl, r0, r1, r2, 5, 6, F_ZNCV, 0, F_ZNCV
    testl_rrr sethsl, r0, r1, r2, 0x100000007, 7, F_ZNCV, 1, F_ZNCV
    testl_rrr sethsl, r0, r1, r2, 7, 0x100000007, F_ZNCV, 0, F_ZNCV
    testl_rrr sethsl, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0, F_ZNCV
    testl_rrr sethsl, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 1, F_ZNCV
    testl_rrr sethsl, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 0, F_ZNCV
    testl_rrr sethsl, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 1, F_ZNCV
    testl_rrr sethsl, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, 0, F_ZNCV
    testl_rrr sethsl, r1, r1, r1, 9, 9, F_ZNCV, 1, F_ZNCV

    /* sethsl a, b, u6 */
    testl_rri sethsl, r0, r1, 5, 5, F_ZNCV, 1, F_ZNCV
    testl_rri sethsl, r0, r1, 5, 0x100000005, F_ZNCV, 1, F_ZNCV

    /* sethsl b, b, s12 */
    testl_rri sethsl, r1, r1, 100, 100, F_ZNCV, 1, F_ZNCV
    testl_rri sethsl, r1, r1, -100, 0xffffffffffffff9c, F_ZNCV, 1, F_ZNCV

    /* sethsl a, b, limm: from 0x80000000 up the limm is zero-extended */
    testl_rri sethsl, r0, r1, 0x80000000, 0x80000000, F_ZNCV, 1, F_ZNCV
    testl_rri sethsl, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, 1, \
             F_ZNCV

    /* sethsl a, b, limm: negative values are sign-extended */
    testl_rri sethsl, r0, r1, -100000, 0xfffffffffffe7960, F_ZNCV, 1, F_ZNCV
    testl_rri sethsl, r0, r1, -0x80000000, 0x80000000, F_ZNCV, 0, F_ZNCV

    /* sethsl a, limm, c */
    testl_rir sethsl, r0, 0x80000000, r2, 0x8000000000000000, F_ZNCV, 0, \
             F_ZNCV

    /* sethsl.f */
    testl_rrr sethsl.f, r0, r1, r2, 5, 5, F_ZNCV, 1, F_Z
    testl_rrr sethsl.f, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0, \
             F_N | F_C
    testl_rrr sethsl.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 1, F_V
    testl_rrr sethsl.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, 1, F_N
    testl_rri sethsl.f, r0, r1, 5, 0x100000005, F_ZNCV, 1, 0

    /* sethsl.cc b, b, c: the result is b when the condition is false */
    testl_rrr sethsl.le, r1, r1, r2, 0x100000007, 7, F_Z, 1, F_Z
    testl_rrr sethsl.le, r1, r1, r2, 0x100000007, 7, 0, 0x100000007, 0
    testl_rri sethsl.eq, r1, r1, 50, 5, F_ZNCV, 0, F_ZNCV
    testl_rri sethsl.eq, r1, r1, 50, 5, F_N | F_C | F_V, 5, F_N | F_C | F_V
    testl_rrr sethsl.ne.f, r1, r1, r2, 0x100000007, 7, F_N, 1, 0
    testl_rrr sethsl.ne.f, r1, r1, r2, 0x100000007, 7, F_Z, 0x100000007, F_Z


    /* ===== SETLEL: a = (b <= (signed) c) ? 1 : 0 ===== */
    /* setlel a, b, c */
    testl_rrr setlel, r0, r1, r2, 5, 5, F_ZNCV, 1, F_ZNCV
    testl_rrr setlel, r0, r1, r2, 5, 6, F_ZNCV, 1, F_ZNCV
    testl_rrr setlel, r0, r1, r2, 0x100000007, 7, F_ZNCV, 0, F_ZNCV
    testl_rrr setlel, r0, r1, r2, 7, 0x100000007, F_ZNCV, 1, F_ZNCV
    testl_rrr setlel, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 1, F_ZNCV
    testl_rrr setlel, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 1, F_ZNCV
    testl_rrr setlel, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 0, F_ZNCV
    testl_rrr setlel, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 1, F_ZNCV
    testl_rrr setlel, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, 0, F_ZNCV
    testl_rrr setlel, r1, r1, r1, 9, 9, F_ZNCV, 1, F_ZNCV

    /* setlel a, b, u6 */
    testl_rri setlel, r0, r1, 5, 5, F_ZNCV, 1, F_ZNCV
    testl_rri setlel, r0, r1, 5, 0x100000005, F_ZNCV, 0, F_ZNCV

    /* setlel b, b, s12 */
    testl_rri setlel, r1, r1, 100, 100, F_ZNCV, 1, F_ZNCV
    testl_rri setlel, r1, r1, -100, 0xffffffffffffff9c, F_ZNCV, 1, F_ZNCV

    /* setlel a, b, limm: from 0x80000000 up the limm is zero-extended */
    testl_rri setlel, r0, r1, 0x80000000, 0x80000000, F_ZNCV, 1, F_ZNCV
    testl_rri setlel, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, 1, \
             F_ZNCV

    /* setlel a, b, limm: negative values are sign-extended */
    testl_rri setlel, r0, r1, -100000, 0xfffffffffffe7960, F_ZNCV, 1, F_ZNCV
    testl_rri setlel, r0, r1, -0x80000000, 0x80000000, F_ZNCV, 0, F_ZNCV

    /* setlel a, limm, c */
    testl_rir setlel, r0, 0x80000000, r2, 0x8000000000000000, F_ZNCV, 0, \
             F_ZNCV

    /* setlel.f */
    testl_rrr setlel.f, r0, r1, r2, 5, 5, F_ZNCV, 1, F_Z
    testl_rrr setlel.f, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 1, \
             F_N | F_C
    testl_rrr setlel.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 1, F_V
    testl_rrr setlel.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, 1, F_N
    testl_rri setlel.f, r0, r1, 5, 0x100000005, F_ZNCV, 0, 0

    /* setlel.cc b, b, c: the result is b when the condition is false */
    testl_rrr setlel.mi, r1, r1, r2, 0x100000007, 7, F_N, 0, F_N
    testl_rrr setlel.mi, r1, r1, r2, 0x100000007, 7, 0, 0x100000007, 0
    testl_rri setlel.lt, r1, r1, 50, 5, F_Z | F_C | F_V, 1, F_Z | F_C | F_V
    testl_rri setlel.lt, r1, r1, 50, 5, F_ZNCV, 5, F_ZNCV
    testl_rrr setlel.hs.f, r1, r1, r2, 0x100000007, 7, F_Z, 0, 0
    testl_rrr setlel.hs.f, r1, r1, r2, 0x100000007, 7, F_C, 0x100000007, F_C


    /* ===== SETGTL: a = (b > (signed) c) ? 1 : 0 ===== */
    /* setgtl a, b, c */
    testl_rrr setgtl, r0, r1, r2, 5, 5, F_ZNCV, 0, F_ZNCV
    testl_rrr setgtl, r0, r1, r2, 5, 6, F_ZNCV, 0, F_ZNCV
    testl_rrr setgtl, r0, r1, r2, 0x100000007, 7, F_ZNCV, 1, F_ZNCV
    testl_rrr setgtl, r0, r1, r2, 7, 0x100000007, F_ZNCV, 0, F_ZNCV
    testl_rrr setgtl, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0, F_ZNCV
    testl_rrr setgtl, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_ZNCV
    testl_rrr setgtl, r0, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, \
             F_ZNCV, 1, F_ZNCV
    testl_rrr setgtl, r0, r1, r2, 0xffffffffffffffff, 1, F_ZNCV, 0, F_ZNCV
    testl_rrr setgtl, r0, r1, r2, 1, 0xffffffffffffffff, F_ZNCV, 1, F_ZNCV
    testl_rrr setgtl, r1, r1, r1, 9, 9, F_ZNCV, 0, F_ZNCV

    /* setgtl a, b, u6 */
    testl_rri setgtl, r0, r1, 5, 5, F_ZNCV, 0, F_ZNCV
    testl_rri setgtl, r0, r1, 5, 0x100000005, F_ZNCV, 1, F_ZNCV

    /* setgtl b, b, s12 */
    testl_rri setgtl, r1, r1, 100, 100, F_ZNCV, 0, F_ZNCV
    testl_rri setgtl, r1, r1, -100, 0xffffffffffffff9c, F_ZNCV, 0, F_ZNCV

    /* setgtl a, b, limm: from 0x80000000 up the limm is zero-extended */
    testl_rri setgtl, r0, r1, 0x80000000, 0x80000000, F_ZNCV, 0, F_ZNCV
    testl_rri setgtl, r0, r1, 0xffffffff, 0xffffffffffffffff, F_ZNCV, 0, \
             F_ZNCV

    /* setgtl a, b, limm: negative values are sign-extended */
    testl_rri setgtl, r0, r1, -100000, 0xfffffffffffe7960, F_ZNCV, 0, F_ZNCV
    testl_rri setgtl, r0, r1, -0x80000000, 0x80000000, F_ZNCV, 1, F_ZNCV

    /* setgtl a, limm, c */
    testl_rir setgtl, r0, 0x80000000, r2, 0x8000000000000000, F_ZNCV, 1, \
             F_ZNCV

    /* setgtl.f */
    testl_rrr setgtl.f, r0, r1, r2, 5, 5, F_ZNCV, 0, F_Z
    testl_rrr setgtl.f, r0, r1, r2, 0x100000000, 0x200000000, F_ZNCV, 0, \
             F_N | F_C
    testl_rrr setgtl.f, r0, r1, r2, 0x8000000000000000, 0x7fffffffffffffff, \
             F_ZNCV, 0, F_V
    testl_rrr setgtl.f, r0, r1, r2, 0xffffffffffffffff, 1, 0, 0, F_N
    testl_rri setgtl.f, r0, r1, 5, 0x100000005, F_ZNCV, 1, 0

    /* setgtl.cc b, b, c: the result is b when the condition is false */
    testl_rrr setgtl.cs, r1, r1, r2, 0x100000007, 7, F_C, 1, F_C
    testl_rrr setgtl.cs, r1, r1, r2, 0x100000007, 7, 0, 0x100000007, 0
    testl_rri setgtl.ne, r1, r1, 50, 5, F_N | F_C | F_V, 0, F_N | F_C | F_V
    testl_rri setgtl.ne, r1, r1, 50, 5, F_ZNCV, 5, F_ZNCV
    testl_rrr setgtl.gt.f, r1, r1, r2, 0x100000007, 7, F_C, 1, 0
    testl_rrr setgtl.gt.f, r1, r1, r2, 0x100000007, 7, F_Z, 0x100000007, F_Z

    test_end
