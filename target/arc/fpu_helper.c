/*
 * ARCv2 HS floating-point helpers.
 */

#include "qemu/osdep.h"
#include "cpu.h"
#include "exec/helper-proto.h"
#include "fpu/softfloat.h"

/* FCVT mode field, shared by the four convert instructions. */
enum {
    FCVT_UINT_TO_FP    = 0x00,
    FCVT_FP_TO_UINT    = 0x01,
    FCVT_INT_TO_FP     = 0x02,
    FCVT_FP_TO_INT     = 0x03,
    FCVT_FP_TO_FP      = 0x04,
    FCVT_FP_TO_UINT_RZ = 0x09,
    FCVT_FP_TO_INT_RZ  = 0x0b
};

static const FloatRoundMode arc_rmode_to_softfloat[] = {
    [AUX_FPU_CTRL_RM_TO_ZERO] = float_round_to_zero,
    [AUX_FPU_CTRL_RM_NEAREST_EVEN] = float_round_nearest_even,
    [AUX_FPU_CTRL_RM_UP] = float_round_up,
    [AUX_FPU_CTRL_RM_DOWN] = float_round_down,
};

static void arc_fpu_apply_rmode(CPUARCState *env)
{
    set_float_rounding_mode(arc_rmode_to_softfloat[env->aux_fpu_ctrl.rounding_mode],
                            &env->fp_status);
}

/* Keep softfloat's sticky flags identical to the architectural FPU_STATUS. */
static void arc_fpu_sync_softfloat(CPUARCState *env)
{
    int flags = 0;

    flags |= env->aux_fpu_status.invalid ? float_flag_invalid : 0;
    flags |= env->aux_fpu_status.div_by_zero ? float_flag_divbyzero : 0;
    flags |= env->aux_fpu_status.overflow ? float_flag_overflow : 0;
    flags |= env->aux_fpu_status.underflow ? float_flag_underflow : 0;
    flags |= env->aux_fpu_status.inexact ? float_flag_inexact : 0;

    set_float_exception_flags(flags, &env->fp_status);
}

static void arc_fpu_status_set_raised(CPUARCState *env, int raised)
{
    if (raised & float_flag_invalid) {
        env->aux_fpu_status.invalid = 1;
    }

    if (raised & float_flag_divbyzero) {
        env->aux_fpu_status.div_by_zero = 1;
    }

    if (raised & float_flag_overflow) {
        env->aux_fpu_status.overflow = 1;
    }

    if (raised & float_flag_underflow) {
        env->aux_fpu_status.underflow = 1;
    }

    if (raised & float_flag_inexact) {
        env->aux_fpu_status.inexact = 1;
    }

    arc_fpu_sync_softfloat(env);
}

void arc_fpu_reset(CPUARCState *env)
{
    set_default_nan_mode(false, &env->fp_status);
    set_float_detect_tininess(float_tininess_after_rounding, &env->fp_status);

    /*
     * According to PRM, the FPU handles the NaNs as follows:
     *
     * 1. If a NaN (quiet or signaling) is supplied as an input to a
     *    floating-point operation, the result of that operation is
     *    the input NaN. However, if the input is an SNaN, the output is
     *    a QNaN. The SNaN is converted to a QNaN by setting the most
     *    significant bit of the significand to 1.
     * 2. For dual operand floating-point instructions, if both source
     *    values are NaNs, the result is selected from the inputs with
     *    the following priority order:
     *      a. Source operand 0 if it is an SNaN
     *      b. Source operand 1 if it is an SNaN
     *      c. Source operand 0 if it is a QNaN
     *      d. Source operand 1 if it is a QNaN
     * 3. For fusedMultiplyAdd and fusedMultiplySubtract floating-point
     *    instructions, the following rules apply:
     *      a. Source operand 2 if it is an SNaN
     *      b. Source operand 0 if it is an SNaN
     *      c. Source operand 1 if it is an SNaN
     *      d. Source operand 2 if it is a QNaN
     *      e. Source operand 0 if it is a QNaN
     *      f. Source operand 1 if it is a QNaN
     */
    set_float_2nan_prop_rule(float_2nan_prop_s_ab, &env->fp_status);
    set_float_3nan_prop_rule(float_3nan_prop_s_cab, &env->fp_status);

    /*
     * For 0 * inf + NaN nSIM returns the default NaN if the accumulator
     * is a QNaN and the silenced accumulator if it is an SNaN.
     */
    set_float_infzeronan_rule(float_infzeronan_dnan_if_qnan, &env->fp_status);

    set_float_default_nan_pattern(0b11000000, &env->fp_status);
    env->aux_fpu_ctrl.rounding_mode = AUX_FPU_CTRL_RM_NEAREST_EVEN;
    arc_fpu_apply_rmode(env);
}

/*
 * Snapshot sticky flags, let one operation raise a clean set, then fold
 * that set back. IVE and DZE raise the extension exception for a new
 * invalid or divide-by-zero result.
 */
static int arc_fpu_begin(CPUARCState *env)
{
    int old = get_float_exception_flags(&env->fp_status);
    set_float_exception_flags(0, &env->fp_status);
    return old;
}

static int arc_fpu_end(CPUARCState *env, int old)
{
    int raised = get_float_exception_flags(&env->fp_status);

    arc_fpu_status_set_raised(env, old | raised);

    if (env->aux_fpu_ctrl.enable_invalid_excp && (raised & float_flag_invalid)) {
        arc_raise_exception(env, ARC_EXCP_EXTENSION,
                            ARC_EXCP_EXTENSION_PARAM_FPU_IV, GETPC());
    }

    if (env->aux_fpu_ctrl.enable_divzero_excp && (raised & float_flag_divbyzero)) {
        arc_raise_exception(env, ARC_EXCP_EXTENSION,
                            ARC_EXCP_EXTENSION_PARAM_FPU_DZ, GETPC());
    }

    return raised;
}

uint32_t HELPER(fs_add)(CPUARCState *env, uint32_t b, uint32_t c)
{
    int old = arc_fpu_begin(env);
    uint32_t r = float32_add(b, c, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint32_t HELPER(fs_sub)(CPUARCState *env, uint32_t b, uint32_t c)
{
    int old = arc_fpu_begin(env);
    uint32_t r = float32_sub(b, c, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint32_t HELPER(fs_mul)(CPUARCState *env, uint32_t b, uint32_t c)
{
    int old = arc_fpu_begin(env);
    uint32_t r = float32_mul(b, c, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint32_t HELPER(fs_div)(CPUARCState *env, uint32_t b, uint32_t c)
{
    int old = arc_fpu_begin(env);
    uint32_t r = float32_div(b, c, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint32_t HELPER(fs_sqrt)(CPUARCState *env, uint32_t b)
{
    int old = arc_fpu_begin(env);
    uint32_t r = float32_sqrt(b, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint32_t HELPER(fs_madd)(CPUARCState *env, uint32_t b, uint32_t c, uint32_t acc)
{
    int old = arc_fpu_begin(env);
    uint32_t r = float32_muladd(b, c, acc, 0, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint32_t HELPER(fs_msub)(CPUARCState *env, uint32_t b, uint32_t c, uint32_t acc)
{
    int old = arc_fpu_begin(env);
    uint32_t r = float32_muladd(b, c, acc, float_muladd_negate_product,
                                &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint64_t HELPER(fd_add)(CPUARCState *env, uint64_t b, uint64_t c)
{
    int old = arc_fpu_begin(env);
    uint64_t r = float64_add(b, c, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint64_t HELPER(fd_sub)(CPUARCState *env, uint64_t b, uint64_t c)
{
    int old = arc_fpu_begin(env);
    uint64_t r = float64_sub(b, c, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint64_t HELPER(fd_mul)(CPUARCState *env, uint64_t b, uint64_t c)
{
    int old = arc_fpu_begin(env);
    uint64_t r = float64_mul(b, c, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint64_t HELPER(fd_div)(CPUARCState *env, uint64_t b, uint64_t c)
{
    int old = arc_fpu_begin(env);
    uint64_t r = float64_div(b, c, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint64_t HELPER(fd_sqrt)(CPUARCState *env, uint64_t b)
{
    int old = arc_fpu_begin(env);
    uint64_t r = float64_sqrt(b, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint64_t HELPER(fd_madd)(CPUARCState *env, uint64_t b, uint64_t c, uint64_t acc)
{
    int old = arc_fpu_begin(env);
    uint64_t r = float64_muladd(b, c, acc, 0, &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

uint64_t HELPER(fd_msub)(CPUARCState *env, uint64_t b, uint64_t c, uint64_t acc)
{
    int old = arc_fpu_begin(env);
    uint64_t r = float64_muladd(b, c, acc, float_muladd_negate_product,
                                &env->fp_status);
    arc_fpu_end(env, old);
    return r;
}

/* Z in bit 0, N in bit 1, C in bit 2, V in bit 3. */
static uint32_t arc_fpu_relation_flags(FloatRelation rel)
{
    if (rel == float_relation_unordered) {
        return 1u << 3;
    }

    if (rel == float_relation_equal) {
        return 1u << 0;
    }

    if (rel == float_relation_less) {
        return (1u << 1) | (1u << 2);
    }

    return 0;
}

static uint32_t arc_fpu_cmp(CPUARCState *env, FloatRelation rel, int old)
{
    uint32_t flags = arc_fpu_relation_flags(rel);
    arc_fpu_end(env, old);
    return flags;
}

uint32_t HELPER(fs_cmp)(CPUARCState *env, uint32_t b, uint32_t c, uint32_t signaling)
{
    int old = arc_fpu_begin(env);

    FloatRelation rel = signaling
        ? float32_compare(b, c, &env->fp_status)
        : float32_compare_quiet(b, c, &env->fp_status);

    return arc_fpu_cmp(env, rel, old);
}

uint32_t HELPER(fd_cmp)(CPUARCState *env, uint64_t b, uint64_t c, uint32_t signaling)
{
    int old = arc_fpu_begin(env);

    FloatRelation rel = signaling
        ? float64_compare(b, c, &env->fp_status)
        : float64_compare_quiet(b, c, &env->fp_status);

    return arc_fpu_cmp(env, rel, old);
}

static void arc_fpu_bad_cvt(CPUARCState *env)
{
    arc_raise_exception(env, ARC_EXCP_ILLEGAL_INSTRUCTION, 0, GETPC());
}

uint32_t HELPER(fcvt32)(CPUARCState *env, uint32_t src, uint32_t mode)
{
    int old = arc_fpu_begin(env);
    uint32_t r;

    switch (mode & 0x3f) {
    case FCVT_UINT_TO_FP:
        r = uint32_to_float32(src, &env->fp_status);
        break;
    case FCVT_FP_TO_UINT:
        r = float32_to_uint32(src, &env->fp_status);
        break;
    case FCVT_INT_TO_FP:
        r = int32_to_float32(src, &env->fp_status);
        break;
    case FCVT_FP_TO_INT:
        r = float32_to_int32(src, &env->fp_status);
        break;
    case FCVT_FP_TO_UINT_RZ:
        r = float32_to_uint32_round_to_zero(src, &env->fp_status);
        break;
    case FCVT_FP_TO_INT_RZ:
        r = float32_to_int32_round_to_zero(src, &env->fp_status);
        break;
    default:
        arc_fpu_end(env, old);
        arc_fpu_bad_cvt(env);
        return 0;
    }

    arc_fpu_end(env, old);

    return r;
}

uint64_t HELPER(fcvt32_64)(CPUARCState *env, uint32_t src, uint32_t mode)
{
    int old = arc_fpu_begin(env);
    uint64_t r;

    switch (mode & 0x3f) {
    case FCVT_UINT_TO_FP:
        r = uint32_to_float64(src, &env->fp_status);
        break;
    case FCVT_FP_TO_UINT:
        r = float32_to_uint64(src, &env->fp_status);
        break;
    case FCVT_INT_TO_FP:
        r = int32_to_float64(src, &env->fp_status);
        break;
    case FCVT_FP_TO_INT:
        r = float32_to_int64(src, &env->fp_status);
        break;
    case FCVT_FP_TO_FP:
        r = float32_to_float64(src, &env->fp_status);
        break;
    case FCVT_FP_TO_UINT_RZ:
        r = float32_to_uint64_round_to_zero(src, &env->fp_status);
        break;
    case FCVT_FP_TO_INT_RZ:
        r = float32_to_int64_round_to_zero(src, &env->fp_status);
        break;
    default:
        arc_fpu_end(env, old);
        arc_fpu_bad_cvt(env);
        return 0;
    }

    arc_fpu_end(env, old);

    return r;
}

uint64_t HELPER(fcvt64)(CPUARCState *env, uint64_t src, uint32_t mode)
{
    int old = arc_fpu_begin(env);
    uint64_t r;

    switch (mode & 0x3f) {
    case FCVT_UINT_TO_FP:
        r = uint64_to_float64(src, &env->fp_status);
        break;
    case FCVT_FP_TO_UINT:
        r = float64_to_uint64(src, &env->fp_status);
        break;
    case FCVT_INT_TO_FP:
        r = int64_to_float64(src, &env->fp_status);
        break;
    case FCVT_FP_TO_INT:
        r = float64_to_int64(src, &env->fp_status);
        break;
    case FCVT_FP_TO_UINT_RZ:
        r = float64_to_uint64_round_to_zero(src, &env->fp_status);
        break;
    case FCVT_FP_TO_INT_RZ:
        r = float64_to_int64_round_to_zero(src, &env->fp_status);
        break;
    default:
        arc_fpu_end(env, old);
        arc_fpu_bad_cvt(env);
        return 0;
    }

    arc_fpu_end(env, old);

    return r;
}

uint32_t HELPER(fcvt64_32)(CPUARCState *env, uint64_t src, uint32_t mode)
{
    int old = arc_fpu_begin(env);
    uint32_t r;

    switch (mode & 0x3f) {
    case FCVT_UINT_TO_FP:
        r = uint64_to_float32(src, &env->fp_status);
        break;
    case FCVT_FP_TO_UINT:
        r = float64_to_uint32(src, &env->fp_status);
        break;
    case FCVT_INT_TO_FP:
        r = int64_to_float32(src, &env->fp_status);
        break;
    case FCVT_FP_TO_INT:
        r = float64_to_int32(src, &env->fp_status);
        break;
    case FCVT_FP_TO_FP:
        r = float64_to_float32(src, &env->fp_status);
        break;
    case FCVT_FP_TO_UINT_RZ:
        r = float64_to_uint32_round_to_zero(src, &env->fp_status);
        break;
    case FCVT_FP_TO_INT_RZ:
        r = float64_to_int32_round_to_zero(src, &env->fp_status);
        break;
    default:
        arc_fpu_end(env, old);
        arc_fpu_bad_cvt(env);
        return 0;
    }

    arc_fpu_end(env, old);

    return r;
}

static void arc_fpu_require_hs(CPUARCState *env, uintptr_t retaddr)
{
    if (!arc_cpu_is_hs(env_archcpu(env))) {
        arc_raise_exception(env, ARC_EXCP_ILLEGAL_INSTRUCTION, 0, retaddr);
    }
}

target_ulong arc_fpu_ctrl_read(CPUARCState *env, uintptr_t retaddr)
{
    arc_fpu_require_hs(env, retaddr);
    return arc_pack_fpu_ctrl(&env->aux_fpu_ctrl);
}

void arc_fpu_ctrl_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_fpu_require_hs(env, retaddr);
    arc_unpack_fpu_ctrl(&env->aux_fpu_ctrl, value);
    arc_fpu_apply_rmode(env);
}

target_ulong arc_fpu_status_read(CPUARCState *env, uintptr_t retaddr)
{
    arc_fpu_require_hs(env, retaddr);
    return arc_pack_fpu_status(&env->aux_fpu_status);
}

void arc_fpu_status_write(CPUARCState *env, target_ulong value, uintptr_t retaddr)
{
    arc_aux_fpu_status_t written;

    arc_fpu_require_hs(env, retaddr);
    arc_unpack_fpu_status(&written, value);

    if (written.flag_write_enable) {
        env->aux_fpu_status.invalid = written.invalid;
        env->aux_fpu_status.div_by_zero = written.div_by_zero;
        env->aux_fpu_status.overflow = written.overflow;
        env->aux_fpu_status.underflow = written.underflow;
        env->aux_fpu_status.inexact = written.inexact;
    } else if (written.clear_all) {
        env->aux_fpu_status.invalid = 0;
        env->aux_fpu_status.div_by_zero = 0;
        env->aux_fpu_status.overflow = 0;
        env->aux_fpu_status.underflow = 0;
        env->aux_fpu_status.inexact = 0;
    } else {
        if (written.clear_invalid) {
            env->aux_fpu_status.invalid = 0;
        }
    
        if (written.clear_div_by_zero) {
            env->aux_fpu_status.div_by_zero = 0;
        }

        if (written.clear_overflow) {
            env->aux_fpu_status.overflow = 0;
        }

        if (written.clear_underflow) {
            env->aux_fpu_status.underflow = 0;
        }

        if (written.clear_inexact) {
            env->aux_fpu_status.inexact = 0;
        }
    }

    arc_fpu_sync_softfloat(env);
}
