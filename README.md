# RISC-V 32-bit Single-Cycle Processor (RV32I)

A single-cycle implementation of the RISC-V RV32I base integer instruction set, written in Verilog.
Designed as a learning project to understand CPU microarchitecture from the ground up.

## Architecture overview

```
                    ┌─────────────┐
                    │ Control Unit│
                    │  (opcode,   │
                    │ funct3/7)   │
                    └──────┬──────┘
                           │ control signals
  ┌────┐   ┌──────────┐   │   ┌──────────┐   ┌─────┐   ┌─────────────┐
  │ PC │──▶│  Instr   │───┼──▶│ Register │──▶│ ALU │──▶│ Data Memory │
  │    │   │  Memory  │   │   │   File   │   │     │   │   (RAM)     │
  └──┬─┘   └──────────┘   │   └────┬─────┘   └──┬──┘   └──────┬──────┘
     │                     │        │             │             │
     │    ┌──────────┐     │        │  ┌───────┐  │             │
     │    │ Imm Gen  │─────┘        │  │ MUX B │──┘             │
     │    └──────────┘              │  └───────┘                │
     │                              │                           │
     │                         ┌────┴────┐                      │
     └─────────────────────────│ MUX WB  │◀─────────────────────┘
            pc_next            └─────────┘
```

All instructions execute in a **single clock cycle**: fetch → decode → execute → memory → write-back.

## Supported instructions

| Type   | Instructions                          |
|--------|---------------------------------------|
| R-type | `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLL`, `SRL`, `SRA`, `SLT`, `SLTU` |
| I-type | `ADDI`, `ANDI`, `ORI`, `XORI`, `SLLI`, `SRLI`, `SRAI`, `SLTI`, `SLTIU` |
| Load   | `LW`                                  |
| Store  | `SW`                                  |
| Branch | `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` |
| Jump   | `JAL`                                 |
| Upper  | `LUI`                                 |

## Project structure

```
├── rtl/                        # Synthesizable Verilog modules
│   ├── alu.v                   # 10-operation ALU with zero flag
│   ├── control_unit.v          # Combinational instruction decoder
│   ├── data_memory.v           # 1 KB data RAM (256 x 32-bit)
│   ├── datapath.v              # Top-level module — connects everything
│   ├── imm_gen.v               # Immediate generator (I/S/B/U/J formats)
│   ├── instruction_memory.v    # Instruction ROM (64 x 32-bit)
│   └── register_file.v         # 32 x 32-bit register file (x0 = 0)
│
├── testbench/                  # Simulation testbenches
│   ├── tb_alu.v                # Unit tests for ALU operations
│   ├── tb_control_unit.v       # Unit tests for control signal decoding
│   ├── tb_data_memory.v        # Unit tests for read/write/overwrite
│   ├── tb_datapath.v           # Integration test (full program execution)
│   ├── tb_imm_gen.v            # Unit tests for all immediate formats
│   ├── tb_instruction_memory.v # Unit tests for instruction fetch
│   └── tb_register_file.v      # Unit tests for register read/write
│
└── programs/
    └── test.hex                # Test program (hex-encoded RV32I instructions)
```

## Module details

### ALU (`alu.v`)
- **Inputs**: two 32-bit operands (`a`, `b`) + 4-bit operation code
- **Outputs**: 32-bit result + zero flag
- Purely combinational — `always @(*)` with case statement
- Supports: ADD, SUB, AND, OR, XOR, SLL, SRL, SRA (arithmetic shift), SLT (signed), SLTU (unsigned)
- Shift amount taken from `b[4:0]` per RISC-V spec

### Register file (`register_file.v`)
- 32 registers x 32 bits
- **Two asynchronous read ports** (rs1, rs2) + **one synchronous write port** (rd)
- Write on rising clock edge, gated by `write_enable`
- Register x0 is hardwired to zero (write-protected)

### Control unit (`control_unit.v`)
- Combinational decoder: opcode/funct3/funct7 → 8 control signals
- Signals: `reg_write`, `alu_src`, `alu_op`, `mem_write`, `mem_read`, `mem_to_reg`, `branch`, `jump`
- Default values prevent latch inference

### Immediate generator (`imm_gen.v`)
- Extracts and sign-extends immediates from all RV32I instruction formats
- Supports: I-type, S-type, B-type, U-type, J-type

### Memories
- **Instruction memory** (`instruction_memory.v`): 64-word ROM, loaded from hex file via `$readmemh`
- **Data memory** (`data_memory.v`): 256-word RAM, synchronous write, asynchronous read, word-aligned access

## Running simulations

### Prerequisites

- [Icarus Verilog](http://iverilog.icarus.com/) (free, open-source)
- [GTKWave](http://gtkwave.sourceforge.net/) (optional, for waveform viewing)

### Run the integration test

```bash
# Compile and simulate
iverilog -o sim.vvp -I rtl rtl/*.v testbench/tb_datapath.v
vvp sim.vvp

# View waveforms (optional)
gtkwave tb_datapath.vcd
```

### Run individual module tests

```bash
# Example: ALU testbench
iverilog -o sim.vvp rtl/alu.v testbench/tb_alu.v
vvp sim.vvp

# Example: Control Unit testbench
iverilog -o sim.vvp rtl/control_unit.v testbench/tb_control_unit.v
vvp sim.vvp
```

## Test program

The test program (`programs/test.hex`) executes these instructions:

```
addi x1, x0, 5       — x1 = 5
addi x2, x0, 10      — x2 = 10
add  x3, x1, x2      — x3 = 15
sub  x4, x2, x1      — x4 = 5
and  x5, x1, x2      — x5 = 0   (0101 & 1010)
or   x6, x1, x2      — x6 = 15  (0101 | 1010)
sw   x3, 0(x0)       — mem[0] = 15
sw   x4, 4(x0)       — mem[4] = 5
lw   x7, 0(x0)       — x7 = 15
lw   x8, 4(x0)       — x8 = 5
add  x9, x7, x8      — x9 = 20
```

It tests the complete data flow: immediate loading → arithmetic → store to memory → load from memory → verify round-trip.

## Known limitations

- Single-cycle only (no pipeline)
- Word-aligned memory access only (no LB/LH/SB/SH)
- No JALR support
- Branch logic uses only the zero flag — BNE/BGE/BGEU require additional logic to function correctly

## License

MIT
