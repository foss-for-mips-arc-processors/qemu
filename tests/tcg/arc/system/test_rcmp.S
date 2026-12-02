/*
 * RCMP: set flags for c - b
 */

#include "macros.inc"

    test_begin

    /* rcmp b, c */
    test_cmp_rr rcmp, r1, r2, 5, 5, F_ZNCV, F_Z
    test_cmp_rr rcmp, r1, r2, 5, 3, F_ZNCV, F_N | F_C
    test_cmp_rr rcmp, r1, r2, 3, 5, F_ZNCV, 0
    test_cmp_rr rcmp, r1, r2, 0, 0, F_ZNCV, F_Z
    test_cmp_rr rcmp, r1, r2, 0xffffffff, 1, F_ZNCV, F_C
    test_cmp_rr rcmp, r1, r2, 0x7fffffff, 0xffffffff, F_ZNCV, F_N
    test_cmp_rr rcmp, r1, r2, 0x80000000, 1, F_ZNCV, F_N | F_C | F_V
    test_cmp_rr rcmp, r1, r2, 0x80000000, 0x80000000, F_ZNCV, F_Z
    test_cmp_rr rcmp, r1, r2, 0xcafebabe, 0xdeadbeef, F_ZNCV, 0

    /* rcmp b, u6 */
    test_cmp_ri rcmp, r1, 63, 63, F_ZNCV, F_Z
    test_cmp_ri rcmp, r1, 10, 5, F_ZNCV, 0
    test_cmp_ri rcmp, r1, 5, 10, F_ZNCV, F_N | F_C

    /* rcmp b, s12 */
    test_cmp_ri rcmp, r1, 100, 100, F_ZNCV, F_Z
    test_cmp_ri rcmp, r1, 1000, 1000, F_ZNCV, F_Z
    test_cmp_ri rcmp, r1, -100, 100, F_ZNCV, F_N
    test_cmp_ri rcmp, r1, -100, -100, F_ZNCV, F_Z
    test_cmp_ri rcmp, r1, -2048, 0, F_ZNCV, F_N

    /* rcmp b, limm */
    test_cmp_ri rcmp, r1, 0x12345678, 0x12345678, F_ZNCV, F_Z
    test_cmp_ri rcmp, r1, 0x12345677, 0x12345678, F_ZNCV, F_N | F_C
    test_cmp_ri rcmp, r1, 0x12345678, 0xffffffff, F_ZNCV, F_C

    /* rcmp limm, c */
    test_cmp_ir rcmp, 0x12345678, r2, 0x12345678, F_ZNCV, F_Z
    test_cmp_ir rcmp, 0x12345678, r2, 0x12345677, F_ZNCV, F_N | F_C
    test_cmp_ir rcmp, 1, r2, 0xffffffff, F_ZNCV, F_N
    test_cmp_ir rcmp, 0x44444444, r2, 0x33333333, F_ZNCV, F_N | F_C

    /* rcmp.cc b, c */
    test_cmp_rr rcmp.eq, r1, r2, 7, 7, F_Z | F_N, F_Z
    test_cmp_rr rcmp.eq, r1, r2, 7, 0, F_N | F_C | F_V, F_N | F_C | F_V
    test_cmp_rr rcmp.ne, r1, r2, 5, 5, 0, F_Z
    test_cmp_rr rcmp.ne, r1, r2, 5, 3, F_Z, F_Z
    test_cmp_rr rcmp.mi, r1, r2, 3, 3, F_N | F_V, F_Z
    test_cmp_rr rcmp.mi, r1, r2, 5, 3, 0, 0
    test_cmp_ri rcmp.cs, r1, 50, 0x12345678, F_C, F_N | F_C
    test_cmp_ri rcmp.cs, r1, 5, 10, 0, 0
    test_cmp_ri rcmp.vs, r1, 7, 7, F_V, F_Z
    test_cmp_rr rcmp.vs, r1, r2, 1, 1, F_N | F_C, F_N | F_C

    test_end
