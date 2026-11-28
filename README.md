# Single-Cycle RISC-V Processor

A 32-bit single-cycle processor written in Verilog. It implements a subset of the RISC-V RV32I instruction set. Every instruction is fetched, decoded, executed and completed in one clock cycle, with no pipeline and no hazard handling.

## Supported Instructions

| Type | Instructions |
|------|--------------|
| R-type | `add`, `sub`, `and`, `or`, `slt` |
| I-type (ALU) | `addi`, `andi`, `ori`, `slti` |
| I-type (load) | `lw` |
| S-type | `sw` |
| B-type | `beq` |
| J-type | `jal` |

## Module Hierarchy

| Module | File | Description |
|--------|------|-------------|
| `datapath` (top) | `datapath.v` | Holds the PC and connects all modules |
| `control` | `control.v` | Control unit; combines the two decoders and decides the next PC |
| `main_decoder` | `main_decoder.v` | Generates the main control signals from the opcode |
| `alu_decoder` | `alu_decoder.v` | Generates the ALU operation code |
| `ALU` | `ALU.v` | add, subtract, AND, OR, slt, plus N/Z/C/V flags |
| `regfile` | `regfile.v` | 32 x 32-bit register file (x0 always reads 0) |
| `imem` | `imemory.v` | Instruction memory, loaded from a hex file |
| `dmem` | `dmemory.v` | Data memory (256 words) |

## Top Module: `datapath`

**Parameters**

| Parameter | Default | Description |
|-----------|---------|-------------|
| `RESET_PC` | `32'h0` | PC value after reset |
| `IMEM_FILE` | `"program.txt"` | Hex file loaded into instruction memory |

**Ports**

| Port | Direction | Width | Description |
|------|-----------|-------|-------------|
| `clk` | Input | 1 | System clock (rising edge) |
| `reset` | Input | 1 | Asynchronous, active high; sets PC to `RESET_PC` |
| `WriteData` | Output | 32 | Value of register rs2 (store data) |
| `DataAdr` | Output | 32 | Data memory address (ALU result) |
| `MemWrite` | Output | 1 | High when the instruction is a store |

## How It Works

Each instruction goes through these steps within one clock cycle:

1. **Fetch:** the instruction memory returns the instruction at the PC, and PC + 4 is calculated.
2. **Decode:** the control unit reads the opcode and funct fields, the register file reads rs1 and rs2, and the immediate is sign-extended in the format given by `ImmSrc`.
3. **Execute:** the ALU operates on rs1 and either rs2 or the immediate (`ALUSrc`). It also outputs the zero flag used by branches.
4. **Memory:** the ALU result is the data memory address. `sw` writes rs2 to memory and `lw` reads from it.
5. **Write-back and next PC:** `ResultSrc` selects the ALU result, memory data, or PC + 4 (for `jal`) to write to rd. The PC becomes PC + immediate if `PCSrc` is high (a jump, or a `beq` with the zero flag set), otherwise PC + 4.

## Simulation

The project includes a testbench (`tb_processor.sv`) and a test program (`program.txt`) based on Harris & Harris. The program exercises add, sub, and, or, slt, addi, lw, sw, beq and jal. If everything works, it writes the value 25 to address 100, and the testbench prints `Simulation succeeded`.

To run it in ModelSim/Questa, start the simulator in the project folder and run:

```
do run.do
```

`run.do` compiles all the files, starts the simulation, adds the waveforms and runs it.

## Files

| File | Purpose |
|------|---------|
| `*.v` | Processor RTL modules |
| `tb_processor.sv` | Top-level testbench |
| `program.txt` | Test program (hex machine code with assembly comments) |
| `run.do` | ModelSim/Questa simulation script |
