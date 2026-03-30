class RTypeEncoder:
    @staticmethod
    def get_instructions():
        return {
            # r-type instructions (opcode 000) - alu operations
            'ADD': {'opcode': '000', 'format': 'R', 'funct': '000'},
            'AND': {'opcode': '000', 'format': 'R', 'funct': '001'},
            'XOR': {'opcode': '000', 'format': 'R', 'funct': '010'},
            'SLT': {'opcode': '000', 'format': 'R', 'funct': '011'},
            'MOVE': {'opcode': '000', 'format': 'R', 'funct': '101'},
            'LSR': {'opcode': '000', 'format': 'R', 'funct': '110'},
            # 'LSL' removed - replaced with HALT instruction (opcode 111)  
            
            # r-type instructions (opcode 010) - memory operations
            'LOAD': {'opcode': '010', 'format': 'R', 'funct': '000'},
            'STORE': {'opcode': '010', 'format': 'R', 'funct': '001'},
        }
    
    @staticmethod
    def encode(opcode, parts, inst_info, parse_register_func):
        # r-type encoding logic
        if len(parts) != 2:
            raise ValueError(f"R-type instruction needs 1 register: {opcode}")
        
        opcode_bits = inst_info['opcode']
        reg_bits = ProcessorAssembler.parse_register(parts[1])
        funct_bits = inst_info['funct']
        
        return opcode_bits + reg_bits + funct_bits

class ITypeEncoder:
    @staticmethod
    def get_instructions():
        return {
            'MOVI': {'opcode': '101', 'format': 'I'},
            'BNZ': {'opcode': '011', 'format': 'I'},
            'BEZ': {'opcode': '100', 'format': 'I'},
            'B': {'opcode': '001', 'format': 'I'}  # Fixed: break is opcode 001
        }
    
    @staticmethod
    def encode(opcode, parts, inst_info, parse_immediate_func, lut):
        # i-type encoding logic here
        # MOVI, LSL, LSR
        # MOVI: 3 bit opcode, 6 bit imm
        # LSL, LSR: 3 bit opcode, 3 bit reg, 3 bit imm
        # Hamming lut (change this for other programs)
        opcode_bits = inst_info['opcode']
        if (len(parts) != 2):
            raise ValueError(f"I-type instruction needs 1 immediate")
        imm_bits = "------"
        if (opcode == 'MOVI'):
            imm_bits = parse_immediate_func(parts[1])
            return opcode_bits + sign_extend(imm_bits, 6)
        else:
            # For branch/jump instructions (B, BEZ, BNZ), use 4-bit jump index with zero padding
            label = parts[1]
            print(f"Label: {label}")
            print(f"lut[label]: {lut[label]}")
            if (label[0].isdigit()):
                imm_bits = parse_immediate_func(label)
            else:
                imm_bits = parse_immediate_func(str(lut[label]))
            # Use only 4 bits for jump index, pad upper 2 bits with zeros
            jump_index = sign_extend(imm_bits, 4)
            return opcode_bits + '00' + jump_index
            

class HaltEncoder:
    @staticmethod
    def get_instructions():
        return {
            'HALT': {'opcode': '111', 'format': 'H'}  # HALT instruction (no operands)
        }

    @staticmethod
    def encode(opcode, parts, inst_info):
        # HALT has no operands, just opcode + zeros
        if len(parts) != 1:
            raise ValueError(f"HALT instruction takes no operands")

        opcode_bits = inst_info['opcode']
        # Fill remaining 6 bits with zeros
        return opcode_bits + '000000'

class ProcessorAssembler:
    def __init__(self):
        # combine all instruction types
        self.INSTRUCTIONS = {}
        self.INSTRUCTIONS.update(RTypeEncoder.get_instructions())
        self.INSTRUCTIONS.update(ITypeEncoder.get_instructions())
        self.INSTRUCTIONS.update(HaltEncoder.get_instructions())
        self.machine_code = []
        self.LABELS = {}

    # Set lut = false if you want to print out the line nums to set your lut to
    def get_labels(self, input_file, lut=True):
        try:
            with open(input_file, 'r') as f:
                lines = f.readlines()

            n_comments = 0
            for line_num, line in enumerate(lines):
                print(f"Line num: {line_num - n_comments}   Line: {line}")
                l = line.strip()
                if (len(l.split()) == 0 or l[:2] == '//'):
                    n_comments += 1
                elif (len(l.split()) == 1):
                    if (l[-1] == ":"): # Found label
                        if (lut):
                            self.LABELS[l[:-1]] = len(self.LABELS)
                        else:
                            self.LABELS[l[:-1]] = line_num - n_comments
                        n_comments += 1   

        except FileNotFoundError:
            print(f"ERROR: Could not find file {input_file}")
        except Exception as e:
            print(f"LABEL ERROR: {e}")
    
    def encode_instruction(self, instruction):
        # route to appropriate encoder
        parts = instruction.replace(',', '').split()
        opcode = parts[0].upper()

        if opcode not in self.INSTRUCTIONS:
            raise ValueError(f"Unknown instruction: {opcode}")

        inst_info = self.INSTRUCTIONS[opcode]
        format_type = inst_info['format']

        # route to appropriate encoder class
        if format_type == 'R':
            return RTypeEncoder.encode(opcode, parts, inst_info, self.parse_register)
        elif format_type == 'I':
            return ITypeEncoder.encode(opcode, parts, inst_info, self.parse_immediate, self.LABELS)
            # Probably don't need self.parse ??? since they can be static methods
        elif format_type == 'H':
            return HaltEncoder.encode(opcode, parts, inst_info)
        else:
            raise ValueError(f"Unknown format type: {format_type}")
    
    @staticmethod
    def parse_register(reg_str):
        # convert 'r1' to '001', r2 to '010', etc.
        if not reg_str.lower().startswith('r'):
            raise ValueError(f"Invalid register: {reg_str}")
        
        reg_num = int(reg_str[1:])  
        if reg_num < 0 or reg_num > 7:
            raise ValueError(f"Register out of range (0-7): {reg_str}")
        
        return format(reg_num, '03b')  # format as 3-bit binary string
    
    @staticmethod
    def parse_immediate(imm_str):
        # convert immediate value to integer
        # handle hex format 
        if imm_str.startswith('0x'):
            return str(bin(int(imm_str, 16))) # some typecasting
        # handle decimal with # prefix 
        elif imm_str.startswith('#'):
            return str(bin(int(imm_str[1:])))
        # handle plain decimal 
        else:
            return str(bin(int(imm_str)))
    
    def assemble(self, input_file, output_file):
        # main assembler function - r-type focus
        print(f"Assembling {input_file} -> {output_file}")
        
        try:
            with open(input_file, 'r') as f:
                lines = f.readlines()

            self.get_labels(input_file)
            print(self.LABELS)
            
            # reset machine code
            self.machine_code = []
            
            # process each line
            for line_num, line in enumerate(lines, 1):
                line = line.strip()

                # Ignore blank lines and inline comments
                if (len(line.split()) == 0):
                    continue

                # Also ignore labels for now
                if (line[-1] == ':'):
                    continue
                
                # skip empty lines and comments
                if not line or line.startswith(';') or line.startswith('//') or line.startswith('#'):
                    continue
                else:
                    pos = line.find('//')
                    if (pos != -1):
                        line = line[:pos]
                
                try:
                    machine_code = self.encode_instruction(line)
                    if (len(machine_code) != 9):
                        raise ValueError(f"Incorrect number of bits for instruction {line_num}")
                    self.machine_code.append(machine_code)
                    print(f"Line {line_num:2d}: {line:20} -> {machine_code}")
                except Exception as e:
                    print(f"ERROR on line {line_num}: {line}")
                    print(f"       {e}")
                    return False
            
            # write output file
            with open(output_file, 'w') as f:
                for i, code in enumerate(self.machine_code):
                    f.write(f"{code}\n")
            
            print(f"\nSUCCESS! {len(self.machine_code)} instructions written to {output_file}")
            return True
            
        except FileNotFoundError:
            print(f"ERROR: Could not find file {input_file}")
            return False
        except Exception as e:
            print(f"ASSEMBLY ERROR: {e}")
            return False
        

def sign_extend(num: str, length: int):
    # also handles the prefix (0b...)
    chum = ""
    if (num[0] == '0'):
        stuff = num[2:]
        chum = '0' * (length - len(stuff))
        return chum + stuff
    else:
        stuff = num[3:]
        chum = '1' * (length - len(stuff))
        return chum + stuff
    

if __name__ == "__main__":
    import sys
    
    assembler = ProcessorAssembler()
    
    if len(sys.argv) == 3:
        input_file = sys.argv[1]
        output_file = sys.argv[2]
        assembler.assemble(input_file, output_file)
    else:
        print("Usage: python assembler.py input.asm output.bin")
        print("testing r-type instructions...")
        
        # as of now all r-types should work, i and b types should map to none
        test_code = """# r-type test program
ADD r2
AND r2
XOR r1
SLT r1
MOVE r1
LOAD r1
STORE r1
MOVI 5
LSR r1 #5
LSL r1 #1
BNZ r1 
BEZ r1 
B r4"""
        
        # with open("test_r.asm", "w") as f:
        #     f.write(test_code)
        
        assembler.assemble("multiply3.asm", "test_r.bin")
