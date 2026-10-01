# 8085 MATLAB Digital Twin

## Project Goal
Educational digital twin of the Intel 8085 in MATLAB: functional core, full ISA, T-state timing with bus signals, App Designer GUI with trace record/playback, and a learning/logic-analyzer layer.

## Current Phase
**Phase 1 - Functional 8085 Core: implemented, all Phase 1 tests passing (under Octave only, see Tests).**
Phases 2-5 not started.

## Architecture
Handle classes: `CPU8085` owns `Registers`, `Flags`, `Memory`. `ALU` is a stateless static class returning `[result, flagsStruct]`. `InstructionDecoder` is a static opcode -> info table. `CPU8085.step()` fetches, decodes, advances PC, executes. No GUI/timing/trace code exists yet.

## Directory Structure
```
setupPaths.m
src/core/         CPU8085 ALU Registers Flags Memory assertByte assertWord
src/instructions/ InstructionDecoder
src/{timing,interrupts,trace,visualization}/  (empty, later phases)
app/ examples/ docs/   (empty)
tests/            testMemory testRegisters testFlags testALU testDecoder testInstructions
                  assertEq assertError runProgram run_all_tests
```

## Implemented Features
- 64 KB memory: read, write, reset, bulk load, dump, range validation
- Registers A B C D E H L, PC, SP with range validation; BC/DE/HL/SP pair access
- Flags S Z AC P CY (always 0/1)
- ALU: add, sub, inr, dcr, ana, ora, xra, cmp
- Decoder, program loading, reset, step, run (HLT or instruction cap)

## Instruction Support
| Instruction | Implemented | Tested | Flags | Addressing Mode |
|---|---|---|---|---|
| MOV r,r / r,M / M,r | Yes | Yes (B,A,C,M) | none | register / register-indirect |
| MVI r / M | Yes | Yes | none | immediate |
| LXI B/D/H/SP | Yes | Yes (H, SP) | none | immediate 16-bit |
| LDA / STA | Yes | Yes | none | direct |
| ADD r/M | Yes | Yes (ADD B) | all | register |
| ADI | Yes | Yes | all | immediate |
| SUB r/M | Yes | Yes (SUB B) | all | register |
| SUI | Yes | Yes | all | immediate |
| INR / DCR r/M | Yes | Yes (B, M) | S Z AC P (CY kept) | register / indirect |
| ANA / ORA / XRA r/M | Yes | Yes (ANA B, ORA B, XRA A) | all | register |
| CMP r/M | Yes | Yes (CMP B) | all | register |
| JMP / JZ / JNZ | Yes | Yes | none | direct |
| NOP | Yes | Only via PC test | none | implied |
| HLT | Yes | Yes | none | implied |

Not every register/opcode variant is individually tested; only listed ones are. Phase 2 will add exhaustive per-opcode coverage.

## CPU State Model
A,B,C,D,E,H,L (8-bit), PC, SP (16-bit), flags S Z AC P CY, `halted`, `IR` (last opcode), `instructionCount`. Reset zeroes all of these but does NOT clear memory. SP is not initialised to any special value.

## Memory Model
65536 x uint8, addresses 0000H-FFFFH, no ROM/RAM split, no wrap-around on bulk load (errors instead). PC wraps modulo 65536 when advancing.

## Timing Model
Not implemented (Phase 3).

## GUI Status
Not started (Phase 4).

## Trace/Recording Status
Not started.

## Tests
Run: `cd tests; run_all_tests`
Result (GNU Octave 8.4.0): **46 tests, 46 passed, 0 failed.** A deliberate ALU mutation made 2 tests fail, confirming the runner detects failures.
**Not run in MATLAB** (none available in the dev environment). Tests are function-based with a custom runner, not `matlab.unittest`; they should run in MATLAB but that is unverified.

## Known Limitations
- Only the Phase 1 subset decodes; others raise `CPU8085:unsupportedOpcode`.
- Instruction execution lives inside `CPU8085` rather than the per-category files in the original layout (DataTransfer.m etc.); to be split in Phase 2.
- ControlUnit.m not created.
- LICENSE not created (choice left to the owner).
- Assumptions (unresolved against the Intel manual, verify before relying on them):
  1. SUB/CMP AC = carry out of bit 3 of A + ~B + 1 (AC=1 when no nibble borrow).
  2. DCR AC = carry out of bit 3 of A + FFH (AC=1 unless low nibble is 0).
  3. ANA sets AC=1; ORA/XRA clear AC and CY.
  4. Unknown/unimplemented opcodes raise an error rather than acting as NOP.
  5. MOV M,M (76H) is HLT, per the ISA.

## Design Decisions
- Handle classes so the CPU is mutated in place (GUI/trace friendly later).
- ALU returns only the flags an operation affects, so INR/DCR naturally preserve CY.
- Validation via property set methods keeps registers/flags always in range.
- Register codes follow opcode encoding: B0 C1 D2 E3 H4 L5 M6 A7.

## Bugs / Issues
None known.

## Future Work
Phases 2-5 as specified in the project brief.

## Change Log
- Phase 1: initial core, decoder, 46 tests.

## Next Steps
1. Review the flag assumptions above against the Intel 8080/8085 manual.
2. Verify tests in real MATLAB.
3. Then start Phase 2.
