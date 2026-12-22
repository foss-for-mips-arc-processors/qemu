# Baseline ISA behavior

## Delay slots

### How a delay slot works

A jump or a branch with the `.d` flag always executes the next
instruction, the delay slot, before the control goes to the target. Without
it the next instruction is executed only when the branch is not taken.

- The size of the delay slot instruction is 2 or 4 bytes.
- `STATUS32.DE` is 1 while the delay slot of a **taken** branch executes. `BTA`
  holds the target. When the branch is not taken, `DE` stays 0 and the delay slot
  is an ordinary instruction: it can be anything, including the instructions that
  are forbidden in the delay slot of a taken branch (e.g., an instruction with
  a LIMM operand).
- `BL.D`, `BLcc.D`, `JL.D` and `JLcc.D` set `BLINK` to the address of the
  instruction after the delay slot, that is the address of the delay slot plus its size.
- Interrupts are not taken while `DE` is 1.
- An exception in the delay slot returns to the delay slot instruction:
  `ERET` and `EFA` are its address, `ERSTATUS.DE` is 1 and `BTA` is saved, so
  that `RTIE` goes to the target after the delay slot is executed. `TRAP_S` is a
  special case, see `arc_cpu_do_interrupt()` in `helper.c`.

### How QEMU does it

- A branch with `.d` sets `DEf` and `BTA` (`arc_gen_set_bta()` and
  `arc_gen_set_bta_imm()` in `translate.h`), only if it is taken. Then it ends
  the TB.
- `arc_get_tb_cpu_state()` puts `STATUS32.DE` to the TB flags
  (`ARC_TBFLAG_DELAY_SLOT`), so the delay slot is always the first instruction
  of a TB with `ctx->in_delay_slot` set. All the checks for the delay slot
  are static for that reason.
- After the delay slot instruction `arc_tr_translate_insn()` clears `DEf` and
  jumps to `BTA`.
- A delay slot of a branch that is not taken is a TB without
  `ctx->in_delay_slot`, so it is translated as any other instruction.

### The exceptions

#### 1. The delay slot of a taken branch: Illegal Instruction Sequence

`ERET` and `EFA` are the address of the delay slot instruction and `ERSTATUS.DE` is 1.

| In the delay slot                                                                                                       | QEMU                                           |
|-------------------------------------------------------------------------------------------------------------------------|------------------------------------------------|
| Any jump or branch: `B`, `Bcc`, `BL`, `BLcc`, `B_S`, `BEQ_S`, `BNE_S`, `Bcc_S`, `BL_S`                                  | `arc_gen_check_not_delay_slot()`               |
| `J`, `Jcc`, `JL`, `JLcc`, `J_S`, `JL_S`, `J_S [blink]`, `JEQ_S`, `JNE_S [blink]`                                        | same                                           |
| `BRcc`, `BRcc_S` (`BREQ_S`, `BRNE_S`), `BBIT0`, `BBIT1`, `DBNZ`                                                         | same                                           |
| `BI`, `BIH`, `JLI_S`                                                                                                    | same                                           |
| `LP`, `LPcc`                                                                                                            | same                                           |
| `RTIE`                                                                                                                  | same                                           |
| `ENTER_S` and `LEAVE_S` with registers (`u7 != 0`)                                                                      | same                                           |
| An instruction with a LIMM **source** operand, any of them (`ADD`, `MOV`, `MOV_S`, `CMP_S`, `ST`, `LD`, `SR`, `LR` ...) | `arc_insn_fetch_limm()`                        |
| `EI_S`                                                                                                                  | not implemented, it raises Illegal Instruction |

- A conditional instruction raises it with a false condition or predicate too.
- A LIMM raises it before any other exception that the instruction may have: `LR r2, [limm]`
  with an undefined AUX register raises Illegal Instruction Sequence, not
  Illegal Instruction. The PRM says the same.
- `ENTER_S` and `LEAVE_S` without registers (`enter_s 0`) are allowed.
- `LIMM` as the destination (`add 0, r2, r2`) is not an operand that is read, and
  there is no LIMM word in the instruction. It is allowed.
- ARCv3: HS5x and HS6x have the same rules, checked with a LIMM instruction.

#### 2. A jump or a branch with `.d` and a LIMM operand: Illegal Instruction

The LIMM would be the first word of the delay slot. `ERET` and `EFA` are the address of
the jump or the branch, `ERSTATUS.DE` is 0, and it does not depend on the condition.

| Instruction                                              | QEMU                                                         |
|----------------------------------------------------------|--------------------------------------------------------------|
| `J.d`, `Jcc.d`, `JL.d`, `JLcc.d` with LIMM as the target | `arc_gen_check_delay_no_limm()` in the `GEN_TRANS_J*` macros |
| `BRcc.d` with LIMM as `b` or `c`                         | `arc_gen_check_delay_no_limm()`                              |
| `BBIT0.d`, `BBIT1.d` with LIMM as `b` or `c`             | same                                                         |

The PRM mentions only the jumps and `BBITn`, nSIM does the same for `BRcc`.
The assembler does not accept any of them, a test has to emit their encodings.

#### 3. Not an exception

- A delay slot of a branch that is not taken, with anything in it.
- The instructions that are not listed above, for example `ENTER_S 0`, a 16-bit
  instruction or `add 0, r2, r2`.

### Tests

All of them are in `tests/tcg/arc/system` and run for ARCv2 (HS and EM) on QEMU and nSIM.
They use `exc_lib.c` and `macros_exc.inc`: the handler of the exception saves ECR,
EFA, ERET and ERSTATUS, clears `STATUS32.DE`, and returns to the test, so one test
checks many instructions. GAS rejects a jump, a branch or a LIMM in a delay slot
(`check` in `tc-arc.c`: "has a jump/branch instruction in its delay slot"), so
the tests emit them as `.short` with the assembly in a comment.

| Test                           | What it checks                                                                                                                                  |
|--------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------|
| `test_delay_slot_flow`         | The jumps, the branches, the loops, `RTIE`, `JLI_S`, `BI`, `BIH`, `ENTER_S` and `LEAVE_S` in the delay slot of `b.d`, true and false conditions |
| `test_delay_slot_branch_kinds` | A `b` in the delay slot of each kind of a taken branch with `.d`: `bl.d`, `jl.d`, `breq.d`, `dbnz.d` ...                                        |
| `test_delay_slot_limm`         | An instruction with LIMM in the delay slot, including a false predicate and an undefined AUX register                                           |
| `test_delay_slot_branch_limm`  | `.d` branches and jumps with a LIMM operand, with a true and a false condition                                                                  |
| `test_delay_slot_allowed`      | `ENTER_S 0`, `LEAVE_S 0`, LIMM as the destination, a false predicate                                                                            |
| `test_delay_slot_not_taken`    | A LIMM instruction, a branch and a jump in the delay slot of a branch that is not taken                                                         |
