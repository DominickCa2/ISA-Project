# CSE 141L Project: Requirements and Constraints

## Project Overview
Design a custom RISC processor with its own ISA, hardware implementation, and assembly programs to execute three specific computational tasks.

---

## 🎯 Functional Requirements

### Core Execution Requirements
- ✅ **Execute Program 1**: Find minimum and maximum Hamming distances among 16 bytes
  - Input: 16 bytes starting at mem[0]
  - Output: min distance → mem[16], max distance → mem[17]

- ✅ **Execute Program 2**: Two-term signed multiplication (A × B)
  - Input: A → mem[0], B → mem[1] (signed 8-bit)
  - Output: 16-bit result → mem[2] (high), mem[3] (low)
  - Must handle two's complement (signed) numbers
  - Or: Positive numbers only with 1/3 letter grade penalty

- ✅ **Execute Program 3**: Three-term signed multiplication (A × B × C)
  - Input: A → mem[0], B → mem[1], C → mem[2] (signed 8-bit)
  - Output: 24-bit result → mem[4] (high), mem[5] (mid), mem[6] (low)
  - Must handle two's complement (signed) numbers
  - Or: Positive numbers only with 1/3 letter grade penalty

### ISA Requirements
- ✅ **Fixed instruction length**: Exactly 9 bits
- ✅ **Instruction formats**: Define all formats with bit field layouts
- ✅ **Operations**: Support all necessary operations for the three programs
  - Arithmetic: ADD, SUB (or equivalent)
  - Logic: AND, OR, XOR
  - Shifts: Left/right shifts
  - Memory: LOAD, STORE
  - Control: Branches/jumps
- ✅ **Register specification**: Define number and type of registers
- ✅ **Addressing modes**: Define how memory/branch addresses are calculated

### Hardware Interface Requirements
- ✅ **Clock input**: System clock
- ✅ **Reset input**: Forces PC to 0, starts first program at address 0
- ✅ **Start input**: 
  - When high: Processor pauses, no writes to data memory
  - When lowered: Processor begins/resumes execution
- ✅ **Done output**:
  - When high: Signals program completion
  - Testbench reads and verifies results
  - Must lower done when start is reasserted

### Memory Requirements
- ✅ **Separate memories**: Instruction memory and data memory
- ✅ **Data memory operations**:
  - Read operands from specified locations
  - Write results to specified locations
  - Single-address access (read OR write, not simultaneous to different locations)

### Control Flow Requirements
- ✅ **Must use branches/jumps**: Manual loop unrolling is NOT allowed
- ✅ **Multiple programs**: Support running all three programs sequentially
- ✅ **Program placement**: Programs stored in instruction memory
  - Program 1 starts at address 0
  - NOPs allowed between programs for alignment

---

## 📊 Non-Functional Requirements

### Performance Goals (Priority Order)
1. **Accuracy**: Execute programs correctly (primary goal)
2. **Simplicity**: Minimize processor hardware complexity
3. **Cycle count**: Minimize total clock cycles needed
4. **Cycle time**: Minimize critical path delay (short cycle time)

### Design Quality
- ✅ **Specification clarity**: ISA must be detailed enough for someone else to write an assembler
- ✅ **Documentation**: Clear explanation of architecture and design decisions
- ✅ **Modularity**: Well-organized hierarchical design
- ✅ **Testability**: Individual components demonstrable in isolation

### Optimization Considerations
- ⚡ **Parallelism**: Operations that don't depend on each other can execute in same cycle
- ⚡ **Serial dependencies**: Identify what must execute sequentially
- ⚠️ **Trade-off awareness**: Avoid dependencies that complicate design
  - Example: Branch target depending on memory operation

---

## 🔒 Hard Constraints

### Instruction Set Constraints
| Constraint | Value | Notes |
|------------|-------|-------|
| Instruction width | **9 bits** | Fixed length, no exceptions |
| Data path width | **8 bits** | All data operations |
| ALU width | **8 bits** | Input and output ports |

### Memory Constraints
| Memory Type | Max Size | Address Width | Data Width |
|-------------|----------|---------------|------------|
| Instruction memory | 2^12 = 4096 entries | ≤12 bits (PC) | 9 bits |
| Data memory | **256 entries** | **8 bits** | 8 bits |

### Register File Constraints
| Constraint | Limit | Notes |
|------------|-------|-------|
| Max registers | **≤64** | Total register file size |
| Write ports | **1** | One register write per instruction |
| Read ports | **≤2** | Two data outputs maximum |
| Flag register writes | Allowed | ALU flags (carry, zero, etc.) can write simultaneously with data |

### Lookup Table (LUT) Constraints
- **Max elements per LUT**: 64 entries
- **Pointer width**: ≤6 bits
- **Output width**: Up to 16 bits (for PC), 9 bits (for machine code), or 8 bits (for data)
- **Prohibited**: Large microcode expansion (e.g., 512-element, 32-bit LUT)

### ALU Constraints
- ✅ Operations must be subset of ARMsim or comparable complexity
- ✅ Cannot have dedicated multiply instruction (must implement shift-and-add)

---

## 🚫 Prohibited Practices

### What You CANNOT Do
- ❌ **Manual loop unrolling**: Must use branch/jump instructions
- ❌ **Microcode expansion**: Cannot map 9-bit instructions to wider internal instructions via large LUT
- ❌ **Single-cycle multiply**: Must implement multiplication algorithmically
- ❌ **Simultaneous different-address memory access**: Can't read from one address while writing to another
- ❌ **Hardware changes between programs**: Same hardware must run all three programs
- ❌ **Exceed memory limits**: Data memory must fit in 256 bytes

---

## ⚙️ Design Constraints

### Architectural Decisions Required
You must specify:
1. **Instruction formats**: How many? What bit fields?
2. **Register count**: How many general-purpose? How many special?
3. **Addressing modes**: How are memory addresses calculated?
4. **Branch mechanism**: PC-relative? Absolute? Lookup table?
5. **ALU operations**: Which operations are supported?

### Implementation Constraints
- ✅ **Platform**: Intel Cyclone IVE (EP4CE40F29C6)
- ✅ **Tools**: 
  - Simulation: Questa/ModelSim
  - Synthesis: Quartus II
  - Language: SystemVerilog
- ✅ **Top level**: Must be schematic + SystemVerilog
- ✅ **Lower levels**: Can be schematic or SystemVerilog

---

## 📋 Deliverables by Milestone

### Milestone 1: ISA Design
- ✅ ISA specification
- ✅ Instruction formats
- ✅ Assembly code for all three programs
- ✅ Architectural overview diagram

### Milestone 2: Component Design
- ✅ Register file implementation
- ✅ ALU implementation
- ✅ Fetch unit (PC + instruction memory)
- ✅ Data memory
- ✅ Timing diagrams demonstrating functionality
- ✅ Top-level schematic

### Milestone 3: Integration
- ✅ Assembler implementation
- ✅ Top-level SystemVerilog (compiles in ModelSim and Quartus)
- ✅ Machine code for programs

### Final: Complete System
- ✅ Fully integrated processor
- ✅ All three programs execute correctly
- ✅ Testbench verification
- ✅ Complete documentation

---

## 🎓 Grading Impact

### Grade Modifiers
| Condition | Impact |
|-----------|--------|
| Only 1 program works | Failing grade |
| Only 2 programs work | Reduced grade |
| All 3 programs work (unsigned only) | -1/3 letter grade |
| All 3 programs work (signed) | Full credit possible |

### Evaluation Criteria
1. **Correctness** (Primary): Do programs produce correct outputs?
2. **Design quality**: ISA design, hardware implementation
3. **Performance**: Cycle count, cycle time (secondary to correctness)
4. **Documentation**: Clarity and completeness of reports

---

## 🎯 Success Criteria Summary

**Minimum for Passing:**
- All 3 programs execute and produce correct results
- ISA specification is complete and clear
- Hardware implements the ISA correctly
- Start/done protocol works properly
- Meets all hard constraints (9-bit, 8-bit, memory limits, etc.)

**For Full Credit:**
- Above requirements met
- Signed (two's complement) multiplication
- Clean, well-documented design
- Reasonable performance

**For Excellence:**
- All of above
- Optimized cycle count
- Short critical path (fast clock)
- Elegant ISA design
- Exceptional documentation

---

## 📝 Key Design Decisions for Your Project

Based on your current design:
- ✅ **Architecture**: Hybrid accumulator + load/store
- ✅ **Registers**: 8 registers (r0-r7), r0 is accumulator
- ✅ **Instruction formats**: R-type, I-type, B-type
- ✅ **Branching**: Lookup table based (BEZ, BNZ, B)
- ✅ **Shifts**: Immediate shifts (LSR, LSL)
- ✅ **Memory**: Register-indirect addressing (LOAD/STORE)

### Outstanding Issues
- ⚠️ STORE instruction address assignment (bug)
- ⚠️ Assembler/hardware opcode mismatches
- ⚠️ Limited to immediate shifts (no variable shifts)
- ⚠️ 16-bit arithmetic carry handling

---

## Quick Reference Card

```
┌─────────────────────────────────────────┐
│ ABSOLUTE CONSTRAINTS                    │
├─────────────────────────────────────────┤
│ Instruction width:    9 bits (fixed)    │
│ Data path width:      8 bits            │
│ Data memory:          256 bytes max     │
│ Instruction memory:   4096 words max    │
│ Register file:        64 registers max  │
│ Must execute:         3 specific programs│
│ Must use:             Branches/loops    │
│ Cannot use:           Single-cycle multiply│
└─────────────────────────────────────────┘
```

---

*Last updated: Based on CSE 141L 2025 Fall Term Project specifications*