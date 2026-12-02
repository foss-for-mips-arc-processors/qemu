/*
 * XBFUL: a = (b >> c[5:0]) & ((1 << (c[11:6] + 1)) - 1)
 */

#include "macros64.inc"

    test_begin

    /* xbful a, b, c */
    testl_rrr xbful, r0, r1, r2, 0x123456789abcdef0, 0x0, F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0x123456789abcdef1, 0x0, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0x8000000000000000, 0x000000000000003f, \
             F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0x7fffffffffffffff, 0x000000000000003f, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0x80000000, 0x20, F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000000000001c8, \
             F_ZNCV, 0x00000000000000ba, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000000000007e0, \
             F_ZNCV, 0x00000000deadbeef, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000000000007d0, \
             F_ZNCV, 0x00000000beefcafe, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000000000001dc, \
             F_ZNCV, 0x00000000000000fc, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x0000000000000fc0, \
             F_ZNCV, 0xdeadbeefcafebabe, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x0000000000000f80, \
             F_ZNCV, 0x5eadbeefcafebabe, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x0000000000000fc1, \
             F_ZNCV, 0x6f56df77e57f5d5f, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x0000000000000fff, \
             F_ZNCV, 0x0000000000000001, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000000000001fc, \
             F_ZNCV, 0x000000000000000d, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000000000009e0, \
             F_ZNCV, 0x00000000deadbeef, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x0000000000000ec4, \
             F_ZNCV, 0x0deadbeefcafebab, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x0000000000000418, \
             F_ZNCV, 0x000000000000efca, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xffffffffffffffff, 0x000000000000005f, \
             F_ZNCV, 0x0000000000000003, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0x80000000, 0x5f, F_ZNCV, 0x1, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000000000007c0, \
             F_ZNCV, 0x00000000cafebabe, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000000000003d0, \
             F_ZNCV, 0x000000000000cafe, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0x0, 0xfc5, F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0xfffffffffffff7d0, \
             F_ZNCV, 0x00000000beefcafe, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0xdeadbeefcafe01c8, \
             F_ZNCV, 0x00000000000000ba, F_ZNCV
    testl_rrr xbful, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000001000000fc, \
             F_ZNCV, 0x000000000000000d, F_ZNCV
    testl_rrr xbful, r1, r1, r2, 0xdeadbeefcafebabe, 0x00000000000007d0, \
             F_ZNCV, 0x00000000beefcafe, F_ZNCV
    testl_rrr xbful, r2, r1, r2, 0xdeadbeefcafebabe, 0x00000000000007d0, \
             F_ZNCV, 0x00000000beefcafe, F_ZNCV
    testl_rrr xbful, r1, r1, r1, 0xe0, 0xe0, F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful, r1, r1, r1, 0x0000010000000fc0, 0x0000010000000fc0, \
             F_ZNCV, 0x0000010000000fc0, F_ZNCV
    testl_rrr xbful, r13, r14, r15, 0xdeadbeefcafebabe, 0x00000000000004e4, \
             F_ZNCV, 0x00000000000adbee, F_ZNCV

    /* xbful a, b, u6: the length is 1 */
    testl_rri xbful, r0, r1, 0, 0x123456789abcdef0, F_ZNCV, 0x0, F_ZNCV
    testl_rri xbful, r0, r1, 0, 0x123456789abcdef1, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri xbful, r0, r1, 63, 0x8000000000000000, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri xbful, r0, r1, 63, 0x7fffffffffffffff, F_ZNCV, 0x0, F_ZNCV
    testl_rri xbful, r0, r1, 32, 0x0000000100000000, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri xbful, r0, r1, 31, 0x80000000, F_ZNCV, 0x1, F_ZNCV
    testl_rri xbful, r0, r1, 33, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000001, F_ZNCV

    /* xbful b, b, s12 */
    testl_rri xbful, r1, r1, 456, 0xdeadbeefcafebabe, F_ZNCV, \
             0x00000000000000ba, F_ZNCV
    testl_rri xbful, r1, r1, 2016, 0xdeadbeefcafebabe, F_ZNCV, \
             0x00000000deadbeef, F_ZNCV
    testl_rri xbful, r1, r1, 2047, 0xdeadbeefcafebabe, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri xbful, r1, r1, -1, 0xdeadbeefcafebabe, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri xbful, r1, r1, -1, 0x7fffffffffffffff, F_ZNCV, 0x0, F_ZNCV
    testl_rri xbful, r1, r1, -32, 0xdeadbeefcafebabe, F_ZNCV, \
             0x00000000deadbeef, F_ZNCV
    testl_rri xbful, r1, r1, -2048, 0xdeadbeefcafebabe, F_ZNCV, \
             0x00000001cafebabe, F_ZNCV
    testl_rri xbful, r1, r1, -2016, 0xffffffffffffffff, F_ZNCV, \
             0x00000000ffffffff, F_ZNCV
    testl_rri xbful, r1, r1, 2000, 0xdeadbeefcafebabe, F_ZNCV, \
             0x00000000beefcafe, F_ZNCV

    /* xbful a, b, limm and xbful a, limm, c */

    /* only the lower 12 bits of limm are used */
    testl_rri xbful, r0, r1, 0x12345678, 0xdeadbeefcafebabe, F_ZNCV, \
             0x00000000000000de, F_ZNCV
    testl_rri xbful, r0, r1, -305419896, 0xdeadbeefcafebabe, F_ZNCV, \
             0x0000003eefcafeba, F_ZNCV
    testl_rri xbful, r0, r1, 0xcafebabe, 0xdeadbeefcafebabe, F_ZNCV, \
             0x0000000000000003, F_ZNCV
    testl_rri xbful, r0, r1, 0x80000000, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000001, F_ZNCV
    testl_rri xbful, r0, r1, 0xfffff804, 0xffffffffffffffff, F_ZNCV, \
             0x00000001ffffffff, F_ZNCV
    testl_rri xbful, r0, r1, 0x1234505f, 0xdeadbeefcafebabe, F_ZNCV, \
             0x0000000000000003, F_ZNCV
    testl_rir xbful, r0, 0xcafebabe, r2, 0x1c8, F_ZNCV, 0xba, F_ZNCV
    testl_rir xbful, r0, 0xcafebabe, r2, 0x1dc, F_ZNCV, 0xc, F_ZNCV
    testl_rir xbful, r0, 0xcafebabe, r2, 0xfc0, F_ZNCV, 0xcafebabe, F_ZNCV
    testl_rir xbful, r0, 0x12345678, r2, 0x81f, F_ZNCV, 0x0, F_ZNCV

    /* xbful.f: only Z is updated */
    testl_rrr xbful.f, r0, r1, r2, 0x0, 0x1c0, F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful.f, r0, r1, r2, 0xdeadbeefcafebabe, 0x00000000000001c0, \
             F_ZNCV, 0x00000000000000be, F_N | F_C | F_V
    testl_rrr xbful.f, r0, r1, r2, 0x123456789abcdef0, 0x00000000000000c0, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful.f, r0, r1, r2, 0x0000000100000000, 0x00000000000007c0, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful.f, r0, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_ZNCV, 0x0000000000000001, F_N | F_C | F_V
    testl_rrr xbful.f, r0, r1, r2, 0xffffffff00000000, 0x00000000000007c0, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful.f, r0, r1, r2, 0x8000000000000000, 0x0000000000000fc0, \
             F_ZNCV, 0x8000000000000000, F_N | F_C | F_V
    testl_rrr xbful.f, r0, r1, r2, 0x8000000000000000, 0x000000000000003f, \
             F_ZNCV, 0x0000000000000001, F_N | F_C | F_V
    testl_rrr xbful.f, r0, r1, r2, 0x7fffffffffffffff, 0x00000000000001ff, \
             F_ZNCV, 0x0, F_ZNCV
    testl_rrr xbful.f, r0, r1, r2, 0xffffffffffffffff, 0x0000000000000fc0, 0, \
             0xffffffffffffffff, 0
    testl_rrr xbful.f, r0, r1, r2, 0x8000000000000000, 0x0000000000000fc0, \
             F_C, 0x8000000000000000, F_C
    testl_rrr xbful.f, r0, r1, r2, 0x8000000000000000, 0x000000000000003f, 0, \
             0x0000000000000001, 0
    testl_rrr xbful.f, r0, r1, r2, 0x0000000100000000, 0x00000000000007c0, 0, \
             0x0, F_Z
    testl_rrr xbful.f, r0, r1, r2, 0x0000000100000000, 0x0000000000000020, \
             F_V, 0x0000000000000001, F_V
    testl_rrr xbful.f, r0, r1, r2, 0xffffffff, 0x7e0, F_N, 0x0, F_Z | F_N
    testl_rrr xbful.f, r0, r1, r2, 0xffffffff, 0x7e0, F_Z | F_N, 0x0, F_Z | F_N
    testl_rri xbful.f, r0, r1, 63, 0x8000000000000000, F_ZNCV, \
             0x0000000000000001, F_N | F_C | F_V
    testl_rri xbful.f, r0, r1, 63, 0x7fffffffffffffff, F_ZNCV, 0x0, F_ZNCV
    testl_rri xbful.f, r1, r1, 2016, 0xffffffff00000000, 0, \
             0x00000000ffffffff, 0
    testl_rri xbful.f, r0, r1, 0xcafebabe, 0xffffffffffffffff, F_ZNCV, \
             0x0000000000000003, F_N | F_C | F_V

    /* xbful.cc b, b, c and xbful.cc b, b, u6 and xbful.cc b, b, limm */
    testl_rrr xbful.eq, r0, r0, r2, 0xdeadbeefcafebabe, 0x00000000000007e0, \
             F_Z, 0x00000000deadbeef, F_Z
    testl_rrr xbful.eq, r0, r0, r2, 0xdeadbeefcafebabe, 0x00000000000007e0, 0, \
             0xdeadbeefcafebabe, 0
    testl_rrr xbful.ne, r0, r0, r2, 0xdeadbeefcafebabe, 0x00000000000001dc, 0, \
             0x00000000000000fc, 0
    testl_rrr xbful.ne, r0, r0, r2, 0xdeadbeefcafebabe, 0x00000000000001dc, \
             F_ZNCV, 0xdeadbeefcafebabe, F_ZNCV
    testl_rri xbful.eq, r0, r0, 63, 0xdeadbeefcafebabe, F_Z, \
             0x0000000000000001, F_Z
    testl_rri xbful.eq, r0, r0, 63, 0xdeadbeefcafebabe, F_C, \
             0xdeadbeefcafebabe, F_C
    testl_rri xbful.cs, r0, r0, 33, 0xdeadbeefcafebabe, F_C, \
             0x0000000000000001, F_C
    testl_rri xbful.cs, r0, r0, 33, 0xdeadbeefcafebabe, F_N | F_V, \
             0xdeadbeefcafebabe, F_N | F_V
    testl_rri xbful.mi, r0, r0, 0xcafebabe, 0xdeadbeefcafebabe, F_N, \
             0x0000000000000003, F_N
    testl_rri xbful.mi, r0, r0, 0xcafebabe, 0xdeadbeefcafebabe, F_Z, \
             0xdeadbeefcafebabe, F_Z
    testl_rrr xbful.vs, r0, r0, r2, 0xdeadbeefcafebabe, 0x00000000000007d0, \
             F_V, 0x00000000beefcafe, F_V
    testl_rrr xbful.vc, r0, r0, r2, 0xdeadbeefcafebabe, 0x00000000000007d0, \
             F_V, 0xdeadbeefcafebabe, F_V

    test_end
