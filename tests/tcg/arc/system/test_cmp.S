/*
 * CMP and CMP_S: set flags for b - c
 *
 * All checks also verify that b and c are not changed.
 */

#include "macros.inc"

    test_begin

    /* cmp b, c */
    test_cmp_rr cmp, r1, r2, 5, 5, F_ZNCV, F_Z
    test_cmp_rr cmp, r1, r2, 5, 3, F_ZNCV, 0
    test_cmp_rr cmp, r1, r2, 3, 5, F_ZNCV, F_N | F_C
    test_cmp_rr cmp, r1, r2, 0, 0, F_ZNCV, F_Z
    test_cmp_rr cmp, r1, r2, 0xffffffff, 1, F_ZNCV, F_N
    test_cmp_rr cmp, r1, r2, 0x7fffffff, 0xffffffff, F_ZNCV, F_N | F_C | F_V
    test_cmp_rr cmp, r1, r2, 0x80000000, 1, F_ZNCV, F_V

    /* cmp b, u6 */
    test_cmp_ri cmp, r1, 63, 63, F_ZNCV, F_Z
    test_cmp_ri cmp, r1, 10, 5, F_ZNCV, F_N | F_C

    /* cmp b, s12 */
    test_cmp_ri cmp, r1, 100, 100, F_ZNCV, F_Z
    test_cmp_ri cmp, r1, 1000, 1000, F_ZNCV, F_Z
    test_cmp_ri cmp, r1, -100, 100, F_ZNCV, F_C
    test_cmp_ri cmp, r1, -2048, 0, F_ZNCV, F_C

    /* cmp b, limm */
    test_cmp_ri cmp, r1, 0x12345678, 0x12345678, F_ZNCV, F_Z
    test_cmp_ri cmp, r1, 0x12345678, 0x12345677, F_ZNCV, F_N | F_C
    test_cmp_ri cmp, r1, 0x12345678, 0xffffffff, F_ZNCV, F_N

    /* cmp limm, c */
    test_cmp_ir cmp, 0x12345678, r2, 0x12345678, F_ZNCV, F_Z
    test_cmp_ir cmp, 0x12345678, r2, 0x12345679, F_ZNCV, F_N | F_C
    test_cmp_ir cmp, 0x80000000, r2, 1, F_ZNCV, F_V

    /* cmp.cc b, c */
    test_cmp_rr cmp.eq, r1, r2, 7, 7, F_Z | F_N, F_Z
    test_cmp_rr cmp.eq, r1, r2, 7, 0, F_N | F_C | F_V, F_N | F_C | F_V
    test_cmp_rr cmp.ne, r1, r2, 5, 5, 0, F_Z
    test_cmp_rr cmp.ne, r1, r2, 5, 3, F_Z, F_Z
    test_cmp_rr cmp.mi, r1, r2, 3, 3, F_N | F_V, F_Z
    test_cmp_rr cmp.mi, r1, r2, 3, 5, 0, 0
    test_cmp_ri cmp.cs, r1, 0x12345678, 0x12345678, F_N | F_C, F_Z
    test_cmp_ri cmp.cs, r1, 0xffffffff, 1, 0, 0
    test_cmp_rr cmp.vs, r1, r2, 1, 1, F_N | F_V, F_Z
    test_cmp_rr cmp.vs, r1, r2, 1, 1, F_N | F_C, F_N | F_C

    /* cmp_s b, h */
    test_cmp_rr cmp_s, r1, r17, 50, 50, F_ZNCV, F_Z
    test_cmp_rr cmp_s, r1, r17, 60, 50, F_ZNCV, 0
    test_cmp_rr cmp_s, r12, r17, 50, 60, F_ZNCV, F_N | F_C

    /* cmp_s h, s3 */
    test_cmp_ri cmp_s, r17, 3, 3, F_ZNCV, F_Z
    test_cmp_ri cmp_s, r17, -1, 0xffffffff, F_ZNCV, F_Z
    test_cmp_ri cmp_s, r17, 6, 0, F_ZNCV, F_N | F_C

    /* cmp_s b, u7 */
    test_cmp_ri cmp_s, r1, 100, 100, F_ZNCV, F_Z
    test_cmp_ri cmp_s, r1, 100, 50, F_ZNCV, F_N | F_C

    test_end
