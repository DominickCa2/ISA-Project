# milestone 2 changes - key modifications


## major changes/progress

### 1. **accumulator architecture **
- r0 designated as accumulator register
- all alu operations use r0 as implicit first operand
- simplified instruction encoding (fewer register fields needed)
- reduced from 3-operand to 2-operand instructions

### 2. **automatic done flag**
- pc-based completion detection: `done = (prog_ct >= end_addr)`
- programmable end address via input port
- should support multiple programs with different lengths

### 3. **jump lookup table system**
- 8-entry jump table for efficient branching
- simplified branch instructions: bez/bnz with zero-comparison only
- unconditional jump (break) using table index
- eliminates complex branch address calculations

### 4. **isa compliance fixes**
- reduced register file to 2 read ports (was 3)
- fixed multiple driver issues in signal routing
- added proper default assignments to prevent latches
- all synthesis errors resolved

### 5. **instruction set updates**
- accumulator-based r-type: `add r1` → `r0 = r0 + r1`
- immediate operations: `movi #5` → `r0 = 5`
- zero-comparison branches: `bez r1, label` → `if (r1 == 0) jump`
- shift operations: `lsr #2` → `r0 = r0 >> 2`

## files modified
- `top_level.sv` - main processor with accumulator architecture
- `reg_file.sv` - 2-port register file with r0 as accumulator  
- `alu.sv` - enhanced with carry support and proper synthesis
- `instruction_mem.sv` - initialized to prevent synthesis warnings

