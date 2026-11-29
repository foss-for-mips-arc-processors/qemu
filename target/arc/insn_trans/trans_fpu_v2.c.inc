#include "translate.h"

/*
 * Implemented FPU instructions for ARC HS with there formats:
 *
 *   FSADD     a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FSSUB     a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FSMUL     a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FSDIV     a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FSMADD    a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FSMSUB    a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FSCMP     b,c     b,u6     b,s12     <.cc> b,c     <.cc> b,u6
 *   FSCMPF    b,c     b,u6     b,s12     <.cc> b,c     <.cc> b,u6
 *   FSSQRT    b,c     b,u6
 *   FCVT32    a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FCVT32_64 a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FDADD     a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FDSUB     a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FDMUL     a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FDDIV     a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FDMADD    a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FDMSUB    a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FDCMP     b,c     b,u6     b,s12     <.cc> b,c     <.cc> b,u6
 *   FDCMPF    b,c     b,u6     b,s12     <.cc> b,c     <.cc> b,u6
 *   FDSQRT    b,c     b,u6
 *   FCVT64    a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *   FCVT64_32 a,b,c   a,b,u6   b,b,s12   <.cc> b,b,c   <.cc> b,b,u6
 *
 * Note that FSABS, FSNEG, FDABS and FDNEG are assembler aliases of
 * BCLR and BXOR.
 */

static void arc_gen_fpu_zncv(TCGv_i32 packed)
{
    tcg_gen_andi_i32(cpu_Zf, packed, 1);
    tcg_gen_extract_i32(cpu_Nf, packed, 1, 1);
    tcg_gen_extract_i32(cpu_Cf, packed, 2, 1);
    tcg_gen_extract_i32(cpu_Vf, packed, 3, 1);
}

/* Single-precision a = b op c pattern */

#define ARC_FPU_FS3(name, helper)                                           \
static bool trans_##name##_dop_reg_reg(DisasContext *ctx,                   \
                                       arg_##name##_dop_reg_reg *a)         \
{                                                                           \
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);                        \
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);                          \
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);                          \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg(ctx, a->a, dst);                                      \
    return true;                                                            \
}                                                                           \
static bool trans_##name##_dop_reg_u6(DisasContext *ctx,                    \
                                      arg_##name##_dop_reg_u6 *a)           \
{                                                                           \
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);                        \
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);                          \
    TCGv_i32 c = arc_insn_load_imm(a->imm);                                 \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg(ctx, a->a, dst);                                      \
    return true;                                                            \
}                                                                           \
static bool trans_##name##_dop_reg_s12(DisasContext *ctx,                   \
                                       arg_##name##_dop_reg_s12 *a)         \
{                                                                           \
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);                        \
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);                          \
    TCGv_i32 c = arc_insn_load_imm(a->imm);                                 \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg(ctx, a->b, dst);                                      \
    return true;                                                            \
}                                                                           \
static bool trans_##name##_dop_cond_reg(DisasContext *ctx,                  \
                                        arg_##name##_dop_cond_reg *a)       \
{                                                                           \
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);                        \
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);                          \
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);                          \
    TCGLabel *skip = gen_new_label();                                       \
    arc_gen_cc_prologue(ctx, a->cond, skip);                                \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg(ctx, a->b, dst);                                      \
    gen_set_label(skip);                                                    \
    return true;                                                            \
}                                                                           \
static bool trans_##name##_dop_cond_u6(DisasContext *ctx,                   \
                                       arg_##name##_dop_cond_u6 *a)         \
{                                                                           \
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);                        \
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);                          \
    TCGv_i32 c = arc_insn_load_imm(a->imm);                                 \
    TCGLabel *skip = gen_new_label();                                       \
    arc_gen_cc_prologue(ctx, a->cond, skip);                                \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg(ctx, a->b, dst);                                      \
    gen_set_label(skip);                                                    \
    return true;                                                            \
}

ARC_FPU_FS3(fsadd, gen_helper_fs_add)
ARC_FPU_FS3(fssub, gen_helper_fs_sub)
ARC_FPU_FS3(fsmul, gen_helper_fs_mul)
ARC_FPU_FS3(fsdiv, gen_helper_fs_div)

static bool trans_fsmadd_dop_reg_reg(DisasContext *ctx, arg_fsmadd_dop_reg_reg *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);

    gen_helper_fs_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->a, dst);

    return true;
}

static bool trans_fsmadd_dop_reg_u6(DisasContext *ctx, arg_fsmadd_dop_reg_u6 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);

    gen_helper_fs_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->a, dst);

    return true;
}

static bool trans_fsmadd_dop_reg_s12(DisasContext *ctx, arg_fsmadd_dop_reg_s12 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);

    gen_helper_fs_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->b, dst);

    return true;
}

static bool trans_fsmadd_dop_cond_reg(DisasContext *ctx, arg_fsmadd_dop_cond_reg *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fs_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fsmadd_dop_cond_u6(DisasContext *ctx, arg_fsmadd_dop_cond_u6 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fs_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fsmsub_dop_reg_reg(DisasContext *ctx, arg_fsmsub_dop_reg_reg *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);

    gen_helper_fs_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->a, dst);

    return true;
}

static bool trans_fsmsub_dop_reg_u6(DisasContext *ctx, arg_fsmsub_dop_reg_u6 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);

    gen_helper_fs_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->a, dst);

    return true;
}

static bool trans_fsmsub_dop_reg_s12(DisasContext *ctx, arg_fsmsub_dop_reg_s12 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);

    gen_helper_fs_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->b, dst);

    return true;
}

static bool trans_fsmsub_dop_cond_reg(DisasContext *ctx, arg_fsmsub_dop_cond_reg *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fs_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fsmsub_dop_cond_u6(DisasContext *ctx, arg_fsmsub_dop_cond_u6 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);
    TCGv_i32 acc = arc_insn_load_gpr(ctx, ARC_REGNUM_ACCL);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fs_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static void arc_gen_fs_cmp(TCGv_i32 b, TCGv_i32 c, bool signaling)
{
    TCGv_i32 flags = tcg_temp_new_i32();
    gen_helper_fs_cmp(flags, tcg_env, b, c, tcg_constant_i32(signaling));
    arc_gen_fpu_zncv(flags);
}

static bool trans_fscmp_reg(DisasContext *ctx, arg_fscmp_reg *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);

    arc_gen_fs_cmp(b, c, false);

    return true;
}

static bool trans_fscmp_u6(DisasContext *ctx, arg_fscmp_u6 *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);

    arc_gen_fs_cmp(b, c, false);

    return true;
}

static bool trans_fscmp_s12(DisasContext *ctx, arg_fscmp_s12 *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);

    arc_gen_fs_cmp(b, c, false);

    return true;
}

static bool trans_fscmp_cond_reg(DisasContext *ctx, arg_fscmp_cond_reg *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    arc_gen_fs_cmp(b, c, false);
    gen_set_label(skip);

    return true;
}

static bool trans_fscmp_cond_u6(DisasContext *ctx, arg_fscmp_cond_u6 *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    arc_gen_fs_cmp(b, c, false);
    gen_set_label(skip);

    return true;
}

static bool trans_fscmpf_reg(DisasContext *ctx, arg_fscmpf_reg *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);

    arc_gen_fs_cmp(b, c, true);

    return true;
}

static bool trans_fscmpf_u6(DisasContext *ctx, arg_fscmpf_u6 *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);

    arc_gen_fs_cmp(b, c, true);

    return true;
}

static bool trans_fscmpf_s12(DisasContext *ctx, arg_fscmpf_s12 *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);

    arc_gen_fs_cmp(b, c, true);

    return true;
}

static bool trans_fscmpf_cond_reg(DisasContext *ctx, arg_fscmpf_cond_reg *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_src_reg(ctx, a->c);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    arc_gen_fs_cmp(b, c, true);
    gen_set_label(skip);

    return true;
}

static bool trans_fscmpf_cond_u6(DisasContext *ctx, arg_fscmpf_cond_u6 *a)
{
    TCGv_i32 b = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 c = arc_insn_load_imm(a->imm);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    arc_gen_fs_cmp(b, c, true);
    gen_set_label(skip);

    return true;
}

static bool trans_fssqrt_reg(DisasContext *ctx, arg_fssqrt_reg *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->c);

    gen_helper_fs_sqrt(dst, tcg_env, src);
    arc_insn_save_reg(ctx, a->b, dst);

    return true;
}

static bool trans_fssqrt_u6(DisasContext *ctx, arg_fssqrt_u6 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 src = arc_insn_load_imm(a->imm);

    gen_helper_fs_sqrt(dst, tcg_env, src);
    arc_insn_save_reg(ctx, a->b, dst);

    return true;
}

/* FCVT32: c (or the immediate) selects the conversion. */

static bool trans_fcvt32_dop_reg_reg(DisasContext *ctx, arg_fcvt32_dop_reg_reg *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_src_reg(ctx, a->c);

    gen_helper_fcvt32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->a, dst);

    return true;
}

static bool trans_fcvt32_dop_reg_u6(DisasContext *ctx, arg_fcvt32_dop_reg_u6 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);

    gen_helper_fcvt32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->a, dst);

    return true;
}

static bool trans_fcvt32_dop_reg_s12(DisasContext *ctx, arg_fcvt32_dop_reg_s12 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);

    gen_helper_fcvt32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->b, dst);

    return true;
}

static bool trans_fcvt32_dop_cond_reg(DisasContext *ctx, arg_fcvt32_dop_cond_reg *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_src_reg(ctx, a->c);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fcvt32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fcvt32_dop_cond_u6(DisasContext *ctx, arg_fcvt32_dop_cond_u6 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fcvt32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

/* 32-bit source, 64-bit destination */

static bool trans_fcvt32_64_dop_reg_reg(DisasContext *ctx,
                                        arg_fcvt32_64_dop_reg_reg *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_src_reg(ctx, a->c);

    gen_helper_fcvt32_64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->a, dst);

    return true;
}

static bool trans_fcvt32_64_dop_reg_u6(DisasContext *ctx,
                                       arg_fcvt32_64_dop_reg_u6 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);

    gen_helper_fcvt32_64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->a, dst);

    return true;
}

static bool trans_fcvt32_64_dop_reg_s12(DisasContext *ctx,
                                        arg_fcvt32_64_dop_reg_s12 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);

    gen_helper_fcvt32_64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->b, dst);

    return true;
}

static bool trans_fcvt32_64_dop_cond_reg(DisasContext *ctx,
                                         arg_fcvt32_64_dop_cond_reg *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_src_reg(ctx, a->c);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fcvt32_64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fcvt32_64_dop_cond_u6(DisasContext *ctx,
                                        arg_fcvt32_64_dop_cond_u6 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i32 src = arc_insn_load_src_reg(ctx, a->b);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fcvt32_64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

/* Double-precision a = b op c pattern */

#define ARC_FPU_FD3(name, helper)                                           \
static bool trans_##name##_dop_reg_reg(DisasContext *ctx,                   \
                                       arg_##name##_dop_reg_reg *a)         \
{                                                                           \
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);                   \
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b,                      \
                                            ARC_REGPAIR_LIMM_DUPLICATE);    \
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c,                      \
                                            ARC_REGPAIR_LIMM_DUPLICATE);    \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg_pair(ctx, a->a, dst);                                 \
    return true;                                                            \
}                                                                           \
static bool trans_##name##_dop_reg_u6(DisasContext *ctx,                    \
                                      arg_##name##_dop_reg_u6 *a)           \
{                                                                           \
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);                   \
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b,                      \
                                            ARC_REGPAIR_LIMM_DUPLICATE);    \
    TCGv_i64 c = arc64_insn_load_imm(a->imm);                               \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg_pair(ctx, a->a, dst);                                 \
    return true;                                                            \
}                                                                           \
static bool trans_##name##_dop_reg_s12(DisasContext *ctx,                   \
                                       arg_##name##_dop_reg_s12 *a)         \
{                                                                           \
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);                   \
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b,                      \
                                            ARC_REGPAIR_LIMM_DUPLICATE);    \
    TCGv_i64 c = arc64_insn_load_imm(a->imm);                               \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg_pair(ctx, a->b, dst);                                 \
    return true;                                                            \
}                                                                           \
static bool trans_##name##_dop_cond_reg(DisasContext *ctx,                  \
                                        arg_##name##_dop_cond_reg *a)       \
{                                                                           \
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);                   \
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b,                      \
                                            ARC_REGPAIR_LIMM_DUPLICATE);    \
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c,                      \
                                            ARC_REGPAIR_LIMM_DUPLICATE);    \
    TCGLabel *skip = gen_new_label();                                       \
    arc_gen_cc_prologue(ctx, a->cond, skip);                                \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg_pair(ctx, a->b, dst);                                 \
    gen_set_label(skip);                                                    \
    return true;                                                            \
}                                                                           \
static bool trans_##name##_dop_cond_u6(DisasContext *ctx,                   \
                                       arg_##name##_dop_cond_u6 *a)         \
{                                                                           \
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);                   \
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b,                      \
                                            ARC_REGPAIR_LIMM_DUPLICATE);    \
    TCGv_i64 c = arc64_insn_load_imm(a->imm);                               \
    TCGLabel *skip = gen_new_label();                                       \
    arc_gen_cc_prologue(ctx, a->cond, skip);                                \
    helper(dst, tcg_env, b, c);                                             \
    arc_insn_save_reg_pair(ctx, a->b, dst);                                 \
    gen_set_label(skip);                                                    \
    return true;                                                            \
}

ARC_FPU_FD3(fdadd, gen_helper_fd_add)
ARC_FPU_FD3(fdsub, gen_helper_fd_sub)
ARC_FPU_FD3(fdmul, gen_helper_fd_mul)
ARC_FPU_FD3(fddiv, gen_helper_fd_div)

static bool trans_fdmadd_dop_reg_reg(DisasContext *ctx, arg_fdmadd_dop_reg_reg *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 acc = arc_gen_load_accumulator();

    gen_helper_fd_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->a, dst);

    return true;
}

static bool trans_fdmadd_dop_reg_u6(DisasContext *ctx, arg_fdmadd_dop_reg_u6 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);
    TCGv_i64 acc = arc_gen_load_accumulator();

    gen_helper_fd_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->a, dst);

    return true;
}

static bool trans_fdmadd_dop_reg_s12(DisasContext *ctx, arg_fdmadd_dop_reg_s12 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);
    TCGv_i64 acc = arc_gen_load_accumulator();

    gen_helper_fd_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->b, dst);

    return true;
}

static bool trans_fdmadd_dop_cond_reg(DisasContext *ctx, arg_fdmadd_dop_cond_reg *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 acc = arc_gen_load_accumulator();
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fd_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fdmadd_dop_cond_u6(DisasContext *ctx, arg_fdmadd_dop_cond_u6 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);
    TCGv_i64 acc = arc_gen_load_accumulator();
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fd_madd(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fdmsub_dop_reg_reg(DisasContext *ctx, arg_fdmsub_dop_reg_reg *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 acc = arc_gen_load_accumulator();

    gen_helper_fd_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->a, dst);

    return true;
}

static bool trans_fdmsub_dop_reg_u6(DisasContext *ctx, arg_fdmsub_dop_reg_u6 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);
    TCGv_i64 acc = arc_gen_load_accumulator();

    gen_helper_fd_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->a, dst);

    return true;
}

static bool trans_fdmsub_dop_reg_s12(DisasContext *ctx, arg_fdmsub_dop_reg_s12 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);
    TCGv_i64 acc = arc_gen_load_accumulator();

    gen_helper_fd_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->b, dst);

    return true;
}

static bool trans_fdmsub_dop_cond_reg(DisasContext *ctx, arg_fdmsub_dop_cond_reg *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 acc = arc_gen_load_accumulator();
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fd_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fdmsub_dop_cond_u6(DisasContext *ctx, arg_fdmsub_dop_cond_u6 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);
    TCGv_i64 acc = arc_gen_load_accumulator();
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fd_msub(dst, tcg_env, b, c, acc);
    arc_insn_save_reg_pair(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static void arc_gen_fd_cmp(TCGv_i64 b, TCGv_i64 c, bool signaling)
{
    TCGv_i32 flags = tcg_temp_new_i32();
    gen_helper_fd_cmp(flags, tcg_env, b, c, tcg_constant_i32(signaling));
    arc_gen_fpu_zncv(flags);
}

static bool trans_fdcmp_reg(DisasContext *ctx, arg_fdcmp_reg *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c, ARC_REGPAIR_LIMM_DUPLICATE);

    arc_gen_fd_cmp(b, c, false);

    return true;
}

static bool trans_fdcmp_u6(DisasContext *ctx, arg_fdcmp_u6 *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);

    arc_gen_fd_cmp(b, c, false);

    return true;
}

static bool trans_fdcmp_s12(DisasContext *ctx, arg_fdcmp_s12 *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);

    arc_gen_fd_cmp(b, c, false);

    return true;
}

static bool trans_fdcmp_cond_reg(DisasContext *ctx, arg_fdcmp_cond_reg *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    arc_gen_fd_cmp(b, c, false);
    gen_set_label(skip);

    return true;
}

static bool trans_fdcmp_cond_u6(DisasContext *ctx, arg_fdcmp_cond_u6 *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    arc_gen_fd_cmp(b, c, false);
    gen_set_label(skip);

    return true;
}

static bool trans_fdcmpf_reg(DisasContext *ctx, arg_fdcmpf_reg *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c, ARC_REGPAIR_LIMM_DUPLICATE);

    arc_gen_fd_cmp(b, c, true);

    return true;
}

static bool trans_fdcmpf_u6(DisasContext *ctx, arg_fdcmpf_u6 *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);

    arc_gen_fd_cmp(b, c, true);

    return true;
}

static bool trans_fdcmpf_s12(DisasContext *ctx, arg_fdcmpf_s12 *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);

    arc_gen_fd_cmp(b, c, true);

    return true;
}

static bool trans_fdcmpf_cond_reg(DisasContext *ctx, arg_fdcmpf_cond_reg *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc_insn_load_src_reg_pair(ctx, a->c, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    arc_gen_fd_cmp(b, c, true);
    gen_set_label(skip);

    return true;
}

static bool trans_fdcmpf_cond_u6(DisasContext *ctx, arg_fdcmpf_cond_u6 *a)
{
    TCGv_i64 b = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i64 c = arc64_insn_load_imm(a->imm);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    arc_gen_fd_cmp(b, c, true);
    gen_set_label(skip);

    return true;
}

static bool trans_fdsqrt_reg(DisasContext *ctx, arg_fdsqrt_reg *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->c, ARC_REGPAIR_LIMM_DUPLICATE);

    gen_helper_fd_sqrt(dst, tcg_env, src);
    arc_insn_save_reg_pair(ctx, a->b, dst);

    return true;
}

static bool trans_fdsqrt_u6(DisasContext *ctx, arg_fdsqrt_u6 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 src = arc64_insn_load_imm(a->imm);

    gen_helper_fd_sqrt(dst, tcg_env, src);
    arc_insn_save_reg_pair(ctx, a->b, dst);

    return true;
}

/* FCVT64: pair in, pair out  */

static bool trans_fcvt64_dop_reg_reg(DisasContext *ctx,
                                     arg_fcvt64_dop_reg_reg *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_src_reg(ctx, a->c);

    gen_helper_fcvt64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->a, dst);

    return true;
}

static bool trans_fcvt64_dop_reg_u6(DisasContext *ctx,
                                    arg_fcvt64_dop_reg_u6 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->a);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);

    gen_helper_fcvt64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->a, dst);

    return true;
}

static bool trans_fcvt64_dop_reg_s12(DisasContext *ctx,
                                     arg_fcvt64_dop_reg_s12 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);

    gen_helper_fcvt64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->b, dst);

    return true;
}

static bool trans_fcvt64_dop_cond_reg(DisasContext *ctx,
                                      arg_fcvt64_dop_cond_reg *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_src_reg(ctx, a->c);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fcvt64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fcvt64_dop_cond_u6(DisasContext *ctx,
                                     arg_fcvt64_dop_cond_u6 *a)
{
    TCGv_i64 dst = arc_insn_load_dst_reg_pair(ctx, a->b);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fcvt64(dst, tcg_env, src, mode);
    arc_insn_save_reg_pair(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

/* FCVT64_32: pair in, 32-bit out */

static bool trans_fcvt64_32_dop_reg_reg(DisasContext *ctx,
                                        arg_fcvt64_32_dop_reg_reg *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_src_reg(ctx, a->c);

    gen_helper_fcvt64_32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->a, dst);

    return true;
}

static bool trans_fcvt64_32_dop_reg_u6(DisasContext *ctx,
                                       arg_fcvt64_32_dop_reg_u6 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->a);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);

    gen_helper_fcvt64_32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->a, dst);

    return true;
}

static bool trans_fcvt64_32_dop_reg_s12(DisasContext *ctx,
                                        arg_fcvt64_32_dop_reg_s12 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);

    gen_helper_fcvt64_32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->b, dst);

    return true;
}

static bool trans_fcvt64_32_dop_cond_reg(DisasContext *ctx,
                                         arg_fcvt64_32_dop_cond_reg *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_src_reg(ctx, a->c);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fcvt64_32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}

static bool trans_fcvt64_32_dop_cond_u6(DisasContext *ctx,
                                        arg_fcvt64_32_dop_cond_u6 *a)
{
    TCGv_i32 dst = arc_insn_load_dst_reg(ctx, a->b);
    TCGv_i64 src = arc_insn_load_src_reg_pair(ctx, a->b, ARC_REGPAIR_LIMM_DUPLICATE);
    TCGv_i32 mode = arc_insn_load_imm(a->imm);
    TCGLabel *skip = gen_new_label();

    arc_gen_cc_prologue(ctx, a->cond, skip);
    gen_helper_fcvt64_32(dst, tcg_env, src, mode);
    arc_insn_save_reg(ctx, a->b, dst);
    gen_set_label(skip);

    return true;
}
