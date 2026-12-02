/*
 * LEAVE_S: restore a run of registers, FP and BLINK from the stack
 *
 * u[6] jumps to BLINK. If u[4] is set, the frame address is in fp
 * and sp is loaded from it first.
 */

#include "macros_frame.inc"

    test_begin
    frame_begin

#ifndef __ARCEM__
    /* The operand u: u[3:0] registers, u[5] blink, the frame is at sp */
    test_leave 0x00
    test_leave 0x01
    test_leave 0x02
    test_leave 0x03
    test_leave 0x07
    test_leave 0x0d
    test_leave 0x0e
    test_leave 0x20
    test_leave 0x21
    test_leave 0x22
    test_leave 0x2e

    /* u[4]: the frame is at fp, and sp is 0 */
    test_leave 0x10, 1
    test_leave 0x11, 1
    test_leave 0x12, 1
    test_leave 0x30, 1
    test_leave 0x31, 1
    test_leave 0x33, 1
    test_leave 0x3d, 1

    /* u[5] and u[6]: blink is loaded from the frame and used as the target,
     * the instruction after leave_s is not executed */
    fill_frame
    MOVW    r2, .Ljump_blink
    STW     r2, [write_buf + FRAME_TOP]
    MOVW    r5, 0
    MOVW    sp, write_buf + FRAME_TOP
    leave_s 0x60
    MOVW    r5, 0xbad
.Ljump_blink:
    fcheck  r5, 0
    fcheck  sp, write_buf + FRAME_TOP + SLOT

    /* u[6] alone: only the jump, no memory is read and sp is not changed */
    fill_frame
    MOVW    r5, 0
    MOVW    blink, .Ljump_only
    MOVW    sp, write_buf + FRAME_TOP
    leave_s 0x40
    MOVW    r5, 0xbad
.Ljump_only:
    fcheck  r5, 0
    fcheck  sp, write_buf + FRAME_TOP
    check_frame_untouched

    /* enter_s and leave_s with the same operand restore everything. The
     * three registers of the run, and blink, are wiped between them */
    fill_frame
    seed_run
    MOVW    sp, write_buf + FRAME_TOP
    enter_s 0x33
    wipe_run 0, 3
    MOVW    blink, 0
    leave_s 0x33
    fcheck  sp, write_buf + FRAME_TOP
    fcheck  fp, FP_PAT
    fcheck  blink, BLINK_PAT
    check_run_unchanged
#endif

    frame_end

    define_bufs
    define_frame_data
