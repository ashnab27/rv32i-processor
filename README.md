# RV32I processor | Five-stage pipeline

This Computer Architecture lab project extends the [single-cycle processor](BASELINE.md) with overlapping execution, operand forwarding, load-use interlocks and dynamic conditional branch prediction. Both cores use the same register file, memories, decoders, immediate generator, comparator and ALU.

## Run the bonus

Extract the entire directory. Start in the folder that contains `RV32I_Full_Test.txt`. The original ModelSim project and `run.do` still target the single-cycle core.

**ModelSim / Questa** — In the Transcript window, run one command at a time. The script compiles the sources into a separate library and loads the selected test.

| Command | What to inspect |
| --- | --- |
| `do bonus.do` | Short demonstration with stage PCs, stalls, operands and redirects |
| `do bonus.do full` | The original 58 checks with the pipelined DUT |
| `do bonus.do compare` | Architectural events compared with the single-cycle core |
| `do bonus.do predictor` | Counter transitions, branch targets and reset |

**Icarus Verilog 12.0** — Run `sh test.sh` in a POSIX shell with `iverilog` and `vvp` on PATH. It runs all five simulations, checks their success messages and regenerates the logs and VCD in `results/`. Inspect the waveform with `gtkwave results/pipeline.vcd`. The archived results come from Icarus. ModelSim execution is unverified.

## How the pipeline works

[Pipeline_Processor.v](pipeline/Pipeline_Processor.v) defines the new top level `pipeline_processor` and the four register boundaries inside `pipeline_datapath`. The rising edge transfers the old values simultaneously using nonblocking assignments.

| Stage | Work | What moves forward |
| --- | --- | --- |
| IF | Fetch a word and predict the next PC | PC, instruction, predicted PC and direction |
| ID | Decode and read operands, bypassing same-edge WB writes | PC, prediction, operand values, register indices, immediate and controls |
| EX | Select forwarded operands, execute and resolve control flow | PC, ALU result, store value, width, destination and write controls |
| MEM | Read combinational memory or commit a valid store | PC, loaded value, ALU result, destination and WB controls |
| WB | Select load data, ALU result or link PC + 4 | Write a valid nonzero destination |

The debug ports refer to different instructions. `pc` and `inst` show fetch, `alu_result` shows EX and `wb` shows writeback. Use the stage valid bits to distinguish live instructions from bubbles. Data in invalid slots can be unknown or stale.

### Three decisions to explain in a demo

1. **Where does each operand come from?** [Forwarding_Unit.v](pipeline/Forwarding_Unit.v) selects the captured operand (00), WB (01) or MEM (10). MEM wins when two older instructions write the same register. Forwarding precedes operand selection so branch comparisons, JALR and store data also see the latest value. A load address cannot substitute for loaded data.
2. **When must fetch wait?** [Hazard_Detection_Unit.v](pipeline/Hazard_Detection_Unit.v) checks only source fields consumed by the decoded opcode. If EX is loading a needed register, hold PC and IF/ID, invalidate ID/EX and allow older instructions to advance. One cycle later WB supplies the data. Register zero never causes a stall.
3. **What if the predicted path is wrong?** [Branch_Predictor.v](pipeline/Branch_Predictor.v) uses 64 two-bit counters indexed by PC bits 7 through 2. They start at 01. A taken branch increments toward 11 and a fall-through decrements toward 00. The high bit selects the B target or PC + 4. EX compares the saved predicted PC with the actual next PC. A mismatch overrides a hold and discards both younger slots. JAL and JALR default to sequential fetch and never train the table.

## Verification evidence

| Run | Observed result |
| --- | --- |
| [Original core](results/baseline.txt) and [pipelined core](results/pipeline.txt) | 58/58 final-state checks passed on each |
| [Comparison](results/comparison.txt) | 122 matching retirements through the first terminal jump, 152 pipeline cycles and 1,024 matching memory words |
| [Directed program](results/hazards.txt) | 28 retired instructions in 45 cycles, 3 load-use stalls, 5 redirects and no incorrect writes |
| [Predictor](results/predictor.txt) | Both saturation limits, target selection, index isolation, training enable and reset passed |

[Comparison_TB.v](tests/Comparison_TB.v) advances the baseline once per valid WB event. It compares PCs, register writes and stores, delaying the store observation one cycle to align MEM with WB. The cores share logic, so this test cannot identify every possible shared ISA bug.

[Pipeline_TB.v](tests/Pipeline_TB.v) loads its own short program after memory initialization. In the [waveform](results/pipeline.vcd), expand `tb_pipeline.dut.DP`. Count the first rising edge after reset release as cycle 1.

| Cycle | What to show |
| --- | --- |
| 5 | ADD at PC 8 uses WB for x1 and MEM for x2 at the same time |
| 7 | Store at PC 20 takes the newest x4 value, 15, instead of 13 |
| 9–10 | Load at PC 24 holds fetch and decode, then EX becomes invalid for one cycle |
| 17, 21, 23, 25 | The loop at PC 52 predicts N, T, T, T against T, T, T, N. The first iteration and exit redirect |
| 35, 38 | Load-to-store and load-to-branch dependencies each stall once |
| 40 | Taken BEQ skips a store and a register write. Memory word 1 and x13 stay zero |

The directed run accounts for 28 instructions + 4 fill cycles + 3 stalls + 2 cycles for each of 5 redirects = 45 cycles. Two of five conditional predictions were correct in this short stress test. This is not a benchmark of typical prediction accuracy. The simulation clock is arbitrary. Measuring speedup requires timing data for both implementations.

## Scope and limitations

The original 132-word program leaves unused instruction slots initialized to NOP. Icarus reports a short-file warning for this reason. Tests use aligned accesses and the original 4 KiB memories. The design assumes combinational instruction and data reads, has no exception handling or cache stalls and does not claim full ISA compliance. Branches 256 bytes apart can share a predictor entry. The Logisim circuit represents the baseline only.
