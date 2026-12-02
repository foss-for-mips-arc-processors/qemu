/*
 * ENTER_S: save a run of registers, FP and BLINK on the stack
 */

#include "macros_frame.inc"

    test_begin
    frame_begin

#ifndef __ARCEM__
    /* The operand u: u[3:0] registers, u[4] fp, u[5] blink */
    test_enter 0x00
    test_enter 0x01
    test_enter 0x02
    test_enter 0x03
    test_enter 0x07
    test_enter 0x0d
    test_enter 0x0e
    test_enter 0x10
    test_enter 0x11
    test_enter 0x12
    test_enter 0x20
    test_enter 0x21
    test_enter 0x22
    test_enter 0x2e
    test_enter 0x30
    test_enter 0x31
    test_enter 0x33
    test_enter 0x3d
#endif

    frame_end

    define_bufs
    define_frame_data
