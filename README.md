# Fault-Tolerant Quad-Core DMR RISC-V Processor (Verilog)

A modular 32-bit single-cycle **RV32I** RISC-V processor scaled into a reconfigurable **Quad-Core Dual Modular Redundancy (DMR)** fault-tolerant architecture with hardware comparison and retry logic in Verilog HDL, verified and implemented for the **Digilent Arty A7-100T (`xc7a100tcsg324-1`)**.

## Architecture Overview

* **Single-Core Base (`rtl/core/`, `rtl/top/`):** Modular 32-bit `RV32I` processor (`ADD`, `SUB`, `AND`, `OR`, `SLT`, load/store, and branch operations) integrated under `RISCV_Top` with instruction-retry (`Retry_Op`) support
* **Quad-Core DMR & Voting (`rtl/dmr/`):** Instantiates four `RISCV_Top` cores organized into two redundant pairs (`Core1`/`Core3` as Pair A, `Core2`/`Core4` as Pair B) monitored by hardware voting/comparison logic to detect core divergence and trigger instruction retry
* **Reconfigurable Synthesizable Top (`synth/Quad_Core.v`):** `QuadCore_Reconfigurable_Top` supports runtime `mode_sel` switching, per-core fault injection (`inject_error[3:0]`), per-pair error flags (`Error_Pair_A`, `Error_Pair_B`), and `System_Retry_Active`, with `(* DONT_TOUCH = "true" *)` attributes preserving all four physical cores through synthesis and optimization
* **Verification (`tb/`):** Unit-level testbenches for core submodules plus single-core (`RISCV_tb.v`) and quad-core DMR (`QuadCore_TB.v`) system testbenches

## Repository Structure

```text
.
├── rtl/
│   ├── core/          # Single-core datapath, control, and memory modules
│   ├── dmr/           # QuadCore_Top.v and Voter_Unit.v
│   └── top/           # Single-core top integration (RISCV_Top.v)
├── synth/             # Standalone FPGA-synthesizable Quad-Core DMR RTL set
├── tb/
│   ├── unit/          # Unit-level submodule testbenches
│   └── system/        # Full-system testbenches (RISCV_tb.v, QuadCore_TB.v)
├── .gitignore
└── README.md
```

## Module Summary

| Path | File(s) | Responsibility |
|---|---|---|
| `rtl/core/` | `Program_Counter.v`, `Instruction_Memory.v` | Instruction fetch address sequencing and instruction storage |
| `rtl/core/` | `Control_Unit.v`, `ALU_Control.v`, `ALU_Source_MUX.v` | Opcode/funct decoding, ALU operation selection, and operand multiplexing |
| `rtl/core/` | `Reg_File.v`, `Extend.v`, `ALU.v`, `Data_Mem.v` | 32-bit register file, immediate generation, arithmetic/logic execution, and data memory |
| `rtl/top/` | `RISCV_Top.v` | Top-level single-core RV32I processor integration |
| `rtl/dmr/` | `Voter_Unit.v`, `QuadCore_Top.v` | Hardware voting/comparison logic and quad-core DMR top-level integration |
| `synth/` | `Quad_Core.v` (`QuadCore_Reconfigurable_Top`), `Voter_Module.v`, `RISCV_Top.v` + core modules | Standalone synthesizable RTL hierarchy for FPGA implementation |

## FPGA Implementation Results (Arty A7-100T)

Post-route out-of-context (`-mode out_of_context`) implementation results for `QuadCore_Reconfigurable_Top` targeting **Xilinx Artix-7 `xc7a100tcsg324-1`** in AMD Vivado at a **50 MHz** (`20.000 ns`) clock constraint.

### Resource Utilization

| Resource | Used | Available | Utilization (%) |
|---|---:|---:|---:|
| Slice LUTs | 1,156 | 63,400 | 1.82% |
| &nbsp;&nbsp;↳ LUT as Memory (LUTRAM) | 304 | 19,000 | 1.60% |
| Slice Registers (FFs) | 120 | 126,800 | 0.09% |
| Block RAM Tiles | 0 | 135 | 0.00% |
| DSP48E1 Slices | 0 | 240 | 0.00% |

*Implementation note: Applying `(* DONT_TOUCH = "true" *)` to all four `RISCV_Top` instances prevents Vivado from merging redundant DMR pairs during synthesis/optimization, yielding exact 4× core scaling (`120` FFs = `4 × 30`, `304` LUTRAMs = `4 × 76`) plus `112` LUTs of comparator, fault-injection, and retry-control overhead.*

### Timing & Power Summary

| Metric | Result |
|---|---|
| Target Clock Frequency | 50.0 MHz (`20.000 ns` period) |
| Worst Negative Slack (WNS) | `+2.717 ns` (`0` failing endpoints / `3,176` total) |
| Worst Hold Slack (WHS) | `+0.194 ns` (`0` failing endpoints / `3,176` total) |
| Worst Pulse Width Slack (WPWS) | `+8.750 ns` (`0` failing endpoints / `600` total) |
| Total On-Chip Power | `0.088 W` (`0.005 W` dynamic, `0.084 W` static) |

## Simulation

### Using Icarus Verilog (`iverilog`)

**Quad-Core DMR System Simulation**
```bash
iverilog -o quad_sim.vvp rtl/core/*.v rtl/top/RISCV_Top.v rtl/dmr/*.v tb/system/QuadCore_TB.v
vvp quad_sim.vvp
```

**Single-Core System Simulation**
```bash
iverilog -o riscv_sim.vvp rtl/core/*.v rtl/top/RISCV_Top.v tb/system/RISCV_tb.v
vvp riscv_sim.vvp
```

### Using AMD Vivado

**GUI Flow**
1. Create an RTL project targeting `xc7a100tcsg324-1` and add `rtl/core/*.v`, `rtl/top/RISCV_Top.v`, and `rtl/dmr/*.v` as **Design Sources** (or add `synth/*.v` for synthesis/implementation).
2. Add `tb/system/QuadCore_TB.v` (or any file from `tb/unit/`) as **Simulation Sources**.
3. Set `QuadCore_TB` as simulation top and run **Behavioral Simulation**.

**CLI Flow (`xsim`)**
```bash
xvlog rtl/core/*.v rtl/top/RISCV_Top.v rtl/dmr/*.v tb/system/QuadCore_TB.v
xelab QuadCore_Reconfigurable_TB -timescale 1ns/1ps -s quad_sim
xsim quad_sim -runall
```

## Verification Coverage

* **Unit Testbenches (`tb/unit/`):** `ALU_TB.v`, `TB_ALU_Control.v`, `TB_ALU_Source_MUX.v`, `TB_Control_Unit.v`, `TB_DataMem.v`, `TB_Extend.v`, `TB_RegFile.v`
* **System Testbenches (`tb/system/`):** `RISCV_tb.v` (single-core), `QuadCore_TB.v` (quad-core DMR and voting)

## Contributors

| GitHub | Module Ownership |
|---|---|
| `akhileeyyy` | Program Counter, Instruction Memory, `RISCV_Top` integration, `RISCV_tb.v`, standalone `synth/` RTL, and documentation |
| `08ajithg-cmyk` | RV32I ALU, ALU Control, ALU Source MUX, unit testbenches, `QuadCore_Top` DMR integration, and `QuadCore_TB.v` |
| `amithegde0404` | Register File, Immediate Extend, unit testbenches, and `Voter_Unit` voting system |
| `charanjeeth449-svg` | Control Unit, Data Memory, and corresponding unit testbenches |
