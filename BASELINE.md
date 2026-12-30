# RV32I single-cycle processor

A 32-bit RISC-V processor built in Verilog for the Computer Organization and Architecture lab at FAST-NUCES Islamabad. This commit preserves the original single-cycle design as a reference for future pipeline work.

**Verification** · [58 of 58 checks passed in Icarus Verilog 12.0](single-cycle-results.txt) across 32 registers and 26 data-memory locations.

## Architecture

Each cycle executes one instruction. The PC, register file and store logic update on the rising clock edge. Separate instruction and data memories allow a fetch and a data access in the same cycle.

| Source | Responsibility |
| --- | --- |
| [Processor_Top.v](Processor_Top.v) and [DataPath.v](DataPath.v) | Connect the controller to the datapath and expose PC, instruction, ALU result and writeback data |
| [Program_Counter.v](Program_Counter.v) and [Instruction_Memory.v](Instruction_Memory.v) | Fetch from a 4 KiB instruction store and select PC + 4 or the target address |
| [Control_Unit.v](Control_Unit.v) and [Immediate_Generator.v](Immediate_Generator.v) | Decode the instruction and assemble I, S, B, U and J immediates |
| [Register_File.v](Register_File.v) | Provide two read ports and one write port across 32 registers, with x0 fixed at zero |
| [ALU.v](ALU.v), [Branch_Comparator.v](Branch_Comparator.v) and [DataPath_Muxes.v](DataPath_Muxes.v) | Perform arithmetic, logic, shifts and comparisons, then select the writeback value |
| [Data_Memory.v](Data_Memory.v) | Handle byte, halfword and word accesses in 4 KiB of data memory |

The core handles integer arithmetic, loads, stores, conditional branches, JAL, JALR, LUI and AUIPC. The baseline omits pipeline registers, forwarding, hazard detection and prediction. The supplied program tests selected behavior and does not establish full ISA compliance.

## Run the simulation

Start in the repository root so the simulator can find [RV32I_Full_Test.txt](RV32I_Full_Test.txt). The Verilog top level is `processor_top` and the simulation top level is `tb_processor`.

### ModelSim or Questa

Open [Processor.mpf](Processor.mpf) or start the simulator in this directory. In the Transcript window run

```tcl
do run.do
```

The script compiles the Verilog files and adds clock, reset, PC, instruction, ALU result and writeback signals to the waveform viewer. The testbench pauses with `$stop` after printing its summary.

### Icarus Verilog

```sh
iverilog -s tb_processor -o processor.vvp *.v
vvp -n processor.vvp
```

Look for `ALL TESTS PASSED` in the output. [Processor_TB.v](Processor_TB.v) checks final state after 200 clock periods following reset release. Icarus warns that the 132-word program is shorter than the 1,024-word instruction memory. The loader initializes unused words to NOP (`00000013`) before loading the program.

## Trace the first two instructions

At PC 0, `lui x1, 0x80000` writes `0x80000000`. At PC 4, `addi x1, x1, 1` reads that value and writes `0x80000001`. Watch `pc`, `inst` and `wb` across the two cycles to follow this dependency.

The original Logisim circuit is included in [Project COA.circ](Project%20COA.circ) for reference. The Verilog simulation runs independently.
