/*
 * Macros for the tests of ENTER_S and LEAVE_S
 *
 * The instructions move a run of registers between the register file and
 * the stack: u[3:0] GPRs, FP if u[4], BLINK if u[5]. The run is r13..r26
 * on ARCv2 and r14..r27 on ARCv3, where r27 is FP. The frame, from the
 * lowest address upwards, is BLINK, run, FP on ARCv2 and FP, BLINK, run on
 * ARCv3. A slot is as wide as a register.
 *
 * The run overlaps r22, r23 and r24, which the harness uses to restore sp
 * and gp, so frame_begin saves sp and gp in memory and frame_end loads them
 * back. The checks of these tests use fcheck, not check, which restores r23
 * and r24 before it fails. The frame is in write_buf: sp is write_buf +
 * FRAME_TOP, there are FRAME_SLOTS slots, and fill_frame fills all of them
 * with FILL. r2, r3 and r4 are the scratch registers.
 */

#include "macros.inc"

#ifdef __ARCV3__
#define FIRST_GPR 14
#else
#define FIRST_GPR 13
#endif
#define MAX_GPRS  14

#ifdef __ARC64_ARCH64__
#define SLOT 8
#define MOVW movl
#define CMPW cmpl
#else
#define SLOT 4
#define MOVW mov
#define CMPW cmp
#endif

#define FRAME_TOP   128
#define FRAME_SLOTS (256 / SLOT)

#define FILL        0x5a5a5a5a
#define BLINK_PAT   0x1357b1b1
#define GPR_PAT(i)  (0x13570000 + (i))
#ifdef __ARCV3__
/* r27 is the last register of the run */
#define FP_PAT      GPR_PAT(13)
#else
#define FP_PAT      0x13570f0f
#endif
#define LEAVE_VAL(s) (0x24680000 + (s))

/* Compare with a register-wide value, fail through frame_end */
.macro fcheck reg, val
    CMPW    \reg, \val
    bne     .Lframe_fail
.endm

/* Check the slot at sp + off * SLOT */
.macro fcheck_slot off, val
    LDW     r2, [sp, (\off) * SLOT]
    fcheck  r2, \val
.endm

/* Check the slot k of the frame area */
.macro fcheck_area k, val
    LDW     r2, [write_buf + (\k) * SLOT]
    fcheck  r2, \val
.endm

.macro frame_begin
    STW     r23, [saved_sp]
    STW     r24, [saved_gp]
.endm

/* Restores r23 and r24 and ends the test */
.macro frame_end
    b       .Lframe_pass
.Lframe_fail:
    LDW     r23, [saved_sp]
    LDW     r24, [saved_gp]
    b       fail
.Lframe_pass:
    LDW     r23, [saved_sp]
    LDW     r24, [saved_gp]
    test_end
.endm

.macro define_frame_data
    .bss
    .balign 8
saved_sp: .space 8
saved_gp: .space 8
    .text
.endm

.macro fill_frame
    mov     r2, write_buf
    mov     r3, FILL
    mov     r4, FRAME_SLOTS
.Lfill\@:
    STW     r3, [r2]
    add     r2, r2, SLOT
    dbnz    r4, .Lfill\@
.endm

/* Seed the run, fp and blink with patterns that tell the registers apart */
.macro seed_run
    .irp n, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27
    .if (\n >= FIRST_GPR) && (\n < FIRST_GPR + MAX_GPRS)
    MOVW    r\n, GPR_PAT(\n - FIRST_GPR)
    .endif
    .endr
#ifndef __ARCV3__
    MOVW    fp, FP_PAT
#endif
    MOVW    blink, BLINK_PAT
.endm

/* The run registers from index first, count of them, are wiped */
.macro wipe_run first, count
    .set _w, 0
    .rept \count
    .set _n, FIRST_GPR + \first + _w
    .irp n, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26
    .if \n == _n
    MOVW    r\n, 0
    .endif
    .endr
    .set _w, _w + 1
    .endr
.endm

/* Slots of the frame, as indexes from the lowest address, for u = imm */
.macro frame_layout imm
    .set _gprs, (\imm) & 15
    .set _fp, ((\imm) >> 4) & 1
    .set _blink, ((\imm) >> 5) & 1
    .set _slots, _gprs + _fp + _blink
#ifdef __ARCV3__
    .set _slot_fp, 0
    .set _slot_blink, _fp
    .set _slot_gpr0, _fp + _blink
#else
    .set _slot_blink, 0
    .set _slot_gpr0, _blink
    .set _slot_fp, _blink + _gprs
#endif
.endm

/*
 * The registers of the run that are not in the frame keep their pattern. If
 * skip is set, the run registers from the index skip are not checked.
 */
.macro check_run_unchanged
    .irp n, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26
    .if (\n >= FIRST_GPR) && (\n < FIRST_GPR + MAX_GPRS)
    fcheck  r\n, GPR_PAT(\n - FIRST_GPR)
    .endif
    .endr
.endm

/*
 * ENTER_S imm: sp is FRAME_TOP, the frame is below it. The registers are
 * not changed, FP is the new sp if u[4], and the slots outside the frame are
 * not written.
 */
.macro test_enter imm
    frame_layout \imm
    fill_frame
    seed_run
    MOVW    sp, write_buf + FRAME_TOP
    enter_s \imm
    fcheck  sp, write_buf + FRAME_TOP - _slots * SLOT
    .if _fp
    fcheck  fp, write_buf + FRAME_TOP - _slots * SLOT
    .else
    fcheck  fp, FP_PAT
    .endif
    fcheck  blink, BLINK_PAT
#ifdef __ARCV3__
    /* r27 is fp, checked above */
    .irp n, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26
    fcheck  r\n, GPR_PAT(\n - FIRST_GPR)
    .endr
#else
    check_run_unchanged
#endif
    /* The frame */
    .if _fp
    fcheck_slot _slot_fp, FP_PAT
    .endif
    .if _blink
    fcheck_slot _slot_blink, BLINK_PAT
    .endif
    .set _i, 0
    .rept _gprs
    fcheck_slot (_slot_gpr0 + _i), GPR_PAT(_i)
    .set _i, _i + 1
    .endr
    /* Everything outside the frame is not changed */
    .set _k, 0
    .rept FRAME_SLOTS
    .if (_k < FRAME_TOP / SLOT - _slots) || (_k >= FRAME_TOP / SLOT)
    fcheck_area _k, FILL
    .endif
    .set _k, _k + 1
    .endr
.endm

/*
 * LEAVE_S imm: the frame is at FRAME_TOP and is filled with LEAVE_VAL, the
 * registers have their patterns. If viafp, the frame address is in fp and
 * sp is 0.
 */
.macro test_leave imm, viafp=0
    frame_layout \imm
    fill_frame
    .set _s, 0
    .rept _slots
    MOVW    r2, LEAVE_VAL(_s)
    STW     r2, [write_buf + FRAME_TOP + _s * SLOT]
    .set _s, _s + 1
    .endr
    seed_run
    .if \viafp
    MOVW    sp, 0
    MOVW    fp, write_buf + FRAME_TOP
    .else
    MOVW    sp, write_buf + FRAME_TOP
    .endif
    leave_s \imm
    fcheck  sp, write_buf + FRAME_TOP + _slots * SLOT
    .if _blink
    fcheck  blink, LEAVE_VAL(_slot_blink)
    .else
    fcheck  blink, BLINK_PAT
    .endif
#ifdef __ARCV3__
    /* fp is r27: the last register of the run, loaded last */
    .if _fp
    fcheck  fp, LEAVE_VAL(_slot_fp)
    .elseif _gprs == MAX_GPRS
    fcheck  fp, LEAVE_VAL(_slot_gpr0 + MAX_GPRS - 1)
    .else
    fcheck  fp, FP_PAT
    .endif
#else
    .if _fp
    fcheck  fp, LEAVE_VAL(_slot_fp)
    .else
    fcheck  fp, FP_PAT
    .endif
#endif
    .irp n, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26
    .if (\n >= FIRST_GPR) && (\n < FIRST_GPR + MAX_GPRS)
    .if (\n - FIRST_GPR) < _gprs
    fcheck  r\n, LEAVE_VAL(_slot_gpr0 + \n - FIRST_GPR)
    .else
    fcheck  r\n, GPR_PAT(\n - FIRST_GPR)
    .endif
    .endif
    .endr
    /* LEAVE_S does not write the memory */
    .set _k, 0
    .rept FRAME_SLOTS
    .if (_k >= FRAME_TOP / SLOT) && (_k < FRAME_TOP / SLOT + _slots)
    fcheck_area _k, LEAVE_VAL(_k - FRAME_TOP / SLOT)
    .else
    fcheck_area _k, FILL
    .endif
    .set _k, _k + 1
    .endr
.endm

/* The whole area is not written */
.macro check_frame_untouched
    .set _k, 0
    .rept FRAME_SLOTS
    fcheck_area _k, FILL
    .set _k, _k + 1
    .endr
.endm
