# CSE141L ISA Project
## Description
We designed this ISA to be able to run 3 programs: 
- Minimum/maximum Hamming distance from a given set of 8-bit values
- Multiply two 2's complement numbers
- Multiply three 2's complement numbers

We implemented this with an accumulator architecture that has 9-bit instructions and an 8-bit datapath. r0 is the accumulator register and r1-r7 are general purpose registers.
## Operations
| Instruction | Type | Bit Breakdown | Example |
| ----------- | ---- | ------------- | ------- |
| BNZ | B | 3-bit opcode (011) <br> 6-bit immediate | Assume r0 != 0 and lut[8] = 3 <br> 1: bnz 8 <br> 2: add r0 <br> 3: add r1 <br> Skips line 2 |
| BEZ | B | 3-bit opcode (100) <br> 6-bit immediate | Assume r0 == 0 and lut[8] = 3 <br> 1: bez 8 <br> 2: add r0 <br> 3: add r1 <br> Skips line 2
| B | B | 3-bit opcode (111) <br> 3-bit register operand | Assume r4 == 6 and lut[6] == 3 <br> 1: b r4 <br> 2: add r0 <br> 3: add r1 <br> Skips line 2 |
| LOAD | R | 3-bit opcode (010) <br> 3-bit register (address) <br> 3-bit function (000) | Assume r1 = 0x4e and <br> address 0x4e contains 0x23 <br> load r1 <br> Result: r0 = 0x23 | 
| STORE | R | 3-bit opcode (010) <br> 3-bit register (address) <br> 3-bit function (001) | Assume r1 = 0x4e and <br> r0 contains 0x23 <br> store r1 <br> Result: [0x4e] = 0x23 |
| ADD | R | 3-bit opcode (000) <br> 3-bit register <br> 3-bit function (000) | add r2 <br> r0 = r0 + r2 |
| AND | R | 3-bit opcode (000) <br> 3-bit register <br> 3-bit function (001) | and r2 <br> r0 = r0 & r2 |
| XOR | R | 3-bit opcode (000) <br> 3-bit register <br> 3-bit function (010) | xor r1 <br> r0 = r0 ^ r1 |
| MOVE | R | 3-bit opcode (000) <br> 3-bit register (dest), 3-bit function (101) | move r1 <br> r0 = r1 |
| SLT | R | 3-bit opcode (000) <br> 3-bit register (check if r0 < this reg) <br> 3-bit function (011) | slt r1 <br> r0 = r0 < r1 ? 1 : 0 |
| LSR | R | 3-bit opcode (000) <br> 3-bit register, 3-bit function (110) | lsr r1 <br> r0 = r0 >> r1 |
| LSL | R | 3-bit opcode (000) <br> 3-bit register, 3-bit function (111) | lsl r1 <br> r0 = r0 << r1 |
| MOVI | I | 3-bit opcode (101) <br> 6-bit immediate | movi 0x3f <br> r0 = 0x3f |
| RESET | ? | 3-bit opcode, 6-bit filler | Ex: reset = 1 <br> reset <br> bnz start |
