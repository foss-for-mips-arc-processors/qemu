/*
 * 64-bit branches: BRccL, BBIT0L, BBIT1L, BREQL_S and BRNEL_S
 */

#include "macros64.inc"

    test_begin

    /* breql, brnel: two registers */
    testl_br_rr breql, r1, r2, 0x100000000, 0x100000000, TAKEN
    testl_br_rr breql, r1, r2, 0x100000000, 0x100000001, SKIPPED
    /* The low halves are equal but the high halves are not */
    testl_br_rr breql, r1, r2, 0x100000001, 1, SKIPPED
    testl_br_rr breql, r1, r2, 0x12345678, 0x12345678, TAKEN
    testl_br_rr brnel, r1, r2, 0x100000000, 0x200000000, TAKEN
    testl_br_rr brnel, r1, r2, 0xabcd, 0xabcd, SKIPPED
    testl_br_rr brnel, r1, r2, 0x100000001, 1, TAKEN
    testl_br_rr breql, r1, r1, 0x8000000000000000, 0x8000000000000000, TAKEN
    testl_br_rr breql, r12, r13, 0xdeadbeefcafef00d, 0xdeadbeefcafef00d, TAKEN

    /* brltl, brgel: signed */
    testl_br_rr brltl, r1, r2, 0xfffffffffffffffe, 1, TAKEN
    testl_br_rr brltl, r1, r2, 5, 5, SKIPPED
    testl_br_rr brltl, r1, r2, 0x8000000000000000, 0, TAKEN
    testl_br_rr brltl, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, SKIPPED
    testl_br_rr brltl, r1, r2, 0x100000000, 0x200000000, TAKEN
    testl_br_rr brltl, r1, r2, 0xffffffff, 0x100000000, TAKEN
    testl_br_rr brgel, r1, r2, 5, 5, TAKEN
    testl_br_rr brgel, r1, r2, 0xffffffffffffffff, 0, SKIPPED
    testl_br_rr brgel, r1, r2, 0x7fffffffffffffff, 0, TAKEN
    testl_br_rr brgel, r1, r2, 0x100000000, 0xffffffff, TAKEN
    testl_br_rr brgel, r1, r2, 0x7fffffffffffffff, 0x8000000000000000, TAKEN

    /* brlol, brhsl: unsigned */
    testl_br_rr brlol, r1, r2, 1, 2, TAKEN
    testl_br_rr brlol, r1, r2, 0x8000000000000000, 1, SKIPPED
    testl_br_rr brlol, r1, r2, 0xffffffff, 0x100000000, TAKEN
    testl_br_rr brlol, r1, r2, 5, 5, SKIPPED
    testl_br_rr brhsl, r1, r2, 0x8000000000000000, 1, TAKEN
    testl_br_rr brhsl, r1, r2, 1, 2, SKIPPED
    testl_br_rr brhsl, r1, r2, 7, 7, TAKEN
    testl_br_rr brhsl, r1, r2, 0x100000000, 0xffffffff, TAKEN

    /* brccl b, u6 */
    testl_br_ri breql, r1, 7, 7, TAKEN
    testl_br_ri breql, r1, 7, 8, SKIPPED
    testl_br_ri breql, r1, 7, 0x100000007, SKIPPED
    testl_br_ri brnel, r1, 7, 0x100000007, TAKEN
    testl_br_ri brltl, r1, 63, 0xffffffffffffffff, TAKEN
    testl_br_ri brltl, r1, 63, 0x100000000, SKIPPED
    testl_br_ri brgel, r1, 63, 0x100000000, TAKEN
    testl_br_ri brlol, r1, 63, 0x100000000, SKIPPED
    testl_br_ri brlol, r1, 63, 1, TAKEN
    testl_br_ri brhsl, r1, 63, 0x8000000000000000, TAKEN

    /* brccl b, limm, the limm is less than 0x80000000 */
    testl_br_ri breql, r1, 0x12345678, 0x12345678, TAKEN
    testl_br_ri breql, r1, 0x12345678, 0x112345678, SKIPPED
    testl_br_ri brltl, r1, 0x12345678, 0xffffffffffffffff, TAKEN

    /* The flags are not changed */
    testl_br_rr breql, r1, r2, 5, 5, TAKEN, F_N | F_C
    testl_br_rr breql, r1, r2, 5, 6, SKIPPED, F_Z | F_V
    testl_br_rr brlol, r1, r2, 1, 2, TAKEN, 0
    testl_br_rr brlol, r1, r2, 2, 1, SKIPPED, F_ZNCV

    /* bbit0l, bbit1l: b, u6 */
    testl_br_ri bbit0l, r1, 0, 0, TAKEN
    testl_br_ri bbit0l, r1, 0, 1, SKIPPED
    testl_br_ri bbit0l, r1, 32, 0x100000000, SKIPPED
    testl_br_ri bbit0l, r1, 32, 0, TAKEN
    testl_br_ri bbit0l, r1, 32, 0xffffffff, TAKEN
    testl_br_ri bbit0l, r1, 63, 0x8000000000000000, SKIPPED
    testl_br_ri bbit0l, r1, 63, 0x7fffffffffffffff, TAKEN
    testl_br_ri bbit0l, r1, 31, 0x80000000, SKIPPED
    testl_br_ri bbit0l, r1, 33, 0x80000000, TAKEN
    testl_br_ri bbit1l, r1, 0, 1, TAKEN
    testl_br_ri bbit1l, r1, 0, 0, SKIPPED
    testl_br_ri bbit1l, r1, 32, 0x100000000, TAKEN
    testl_br_ri bbit1l, r1, 32, 0xffffffff, SKIPPED
    testl_br_ri bbit1l, r1, 63, 0x8000000000000000, TAKEN
    testl_br_ri bbit1l, r1, 62, 0x8000000000000000, SKIPPED
    testl_br_ri bbit1l, r1, 31, 0x80000000, TAKEN
    testl_br_ri bbit1l, r1, 63, 0xffffffff, SKIPPED

    /* bbit0l, bbit1l: b, c, only c & 63 is used */
    testl_br_rr bbit1l, r1, r2, 0x8000000000000000, 63, TAKEN
    testl_br_rr bbit0l, r1, r2, 0x100000000, 32, SKIPPED
    testl_br_rr bbit1l, r1, r2, 1, 64, TAKEN
    testl_br_rr bbit1l, r1, r2, 2, 64, SKIPPED
    testl_br_rr bbit1l, r1, r2, 1, 0x100000000, TAKEN
    testl_br_rr bbit0l, r1, r2, 0x8000000000000000, 0xffffffffffffffff, SKIPPED
    testl_br_rr bbit1l, r1, r2, 0x8000000000000000, 0xffffffffffffffff, TAKEN
    testl_br_rr bbit1l, r1, r2, 0x100000000, 0x20, TAKEN

    /* bbitnl: the flags are not changed */
    testl_br_ri bbit0l, r1, 0, 0, TAKEN, F_N | F_C
    testl_br_ri bbit1l, r1, 63, 0, SKIPPED, F_Z | F_V

    /* The delay slot is executed if the branch is taken or not */
    mov     r1, 0
    mov     r3, 0xdead
    testl_br_rr breql.d, r4, r5, 5, 5, TAKEN, F_ZNCV, "mov_s r1, r3"
    check   r1, 0xdead
    mov     r1, 0
    testl_br_rr brnel.d, r4, r5, 0x100000000, 0x100000000, SKIPPED, F_ZNCV, "add r1, r1, 0x123"
    check   r1, 0x123
    mov     r1, 0
    testl_br_ri bbit1l.d, r4, 32, 0x100000000, TAKEN, F_ZNCV, "mov_s r1, r3"
    check   r1, 0xdead
    mov     r1, 0
    testl_br_ri bbit0l.d, r4, 32, 0x100000000, SKIPPED, F_ZNCV, "add r1, r1, 0x123"
    check   r1, 0x123

    /* breql_s, brnel_s: b, 0, compared as 64-bit */
    testl_br_ri breql_s, r1, 0, 0, TAKEN
    testl_br_ri breql_s, r1, 0, 1, SKIPPED
    testl_br_ri breql_s, r1, 0, 0x100000000, SKIPPED
    testl_br_ri breql_s, r12, 0, 0, TAKEN
    testl_br_ri brnel_s, r1, 0, 0x100000000, TAKEN
    testl_br_ri brnel_s, r1, 0, 0, SKIPPED
    testl_br_ri brnel_s, r1, 0, 0x8000000000000000, TAKEN
    testl_br_ri breql_s, r1, 0, 0, TAKEN, 0
    testl_br_ri brnel_s, r1, 0, 5, TAKEN, F_ZNCV

    test_end
