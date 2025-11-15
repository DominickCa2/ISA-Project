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
            
            # r-type instructions (opcode 010) - memory operations
            'LOAD': {'opcode': '010', 'format': 'R', 'funct': '000'},
            'STORE': {'opcode': '010', 'format': 'R', 'funct': '001'},
            
            # b-type instructions - branch operations
            'BNZ': {'opcode': '011', 'format': 'B'},
            'BEZ': {'opcode': '100', 'format': 'B'},
            'B': {'opcode': '101', 'format': 'B'},  # conflict with movi
            
            # i-type instructions
            'MOVI': {'opcode': '101', 'format': 'I'},  # conflict with B? (should think of a different opcode)
            'LSR': {'opcode': '110', 'format': 'I'},   
            'LSL': {'opcode': '111', 'format': 'I'},  
        }
    
    @staticmethod
    def encode(opcode, parts, inst_info, parse_register_func):
        # r-type encoding logic
        if len(parts) != 2:
            raise ValueError(f"R-type instruction needs 1 register: {opcode}")
        
        opcode_bits = inst_info['opcode']
        reg_bits = parse_register_func(parts[1])
        funct_bits = inst_info['funct']
        
        return opcode_bits + reg_bits + funct_bits

class ITypeEncoder:
    @staticmethod
    def get_instructions():
        return {
            'MOVI': {'opcode': '101', 'format': 'I'},
            'LSR': {'opcode': '110', 'format': 'I'},
            'LSL': {'opcode': '111', 'format': 'I'}
        }
    
    @staticmethod
    def encode(opcode, parts, inst_info, parse_immediate_func):
        # i-type encoding logic here
        pass

class BTypeEncoder:
    @staticmethod
    def get_instructions():
        return {
            'BNZ': {'opcode': '011', 'format': 'B'},
            'BEZ': {'opcode': '100', 'format': 'B'},
            'B': {'opcode': '101', 'format': 'B'}
        }
    
    @staticmethod
    def encode(opcode, parts, inst_info, parse_immediate_func):
        # b-type encoding logic here
        pass

class ProcessorAssembler:
    def __init__(self):
        # combine all instruction types
        self.INSTRUCTIONS = {}
        self.INSTRUCTIONS.update(RTypeEncoder.get_instructions())
        self.INSTRUCTIONS.update(ITypeEncoder.get_instructions())
        
        self.machine_code = []
    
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
            return ITypeEncoder.encode(opcode, parts, inst_info, self.parse_immediate)
        elif format_type == 'B':
            return BTypeEncoder.encode(opcode, parts, inst_info, self.parse_register)
        else:
            raise ValueError(f"Unknown format type: {format_type}")
    
    def parse_register(self, reg_str):
        # convert 'r1' to '001', r2 to '010', etc.
        if not reg_str.lower().startswith('r'):
            raise ValueError(f"Invalid register: {reg_str}")
        
        reg_num = int(reg_str[1:])  
        if reg_num < 0 or reg_num > 7:
            raise ValueError(f"Register out of range (0-7): {reg_str}")
        
        return format(reg_num, '03b')  # format as 3-bit binary string
    
    def parse_immediate(self, imm_str):
        # convert immediate value to integer
        # handle hex format 
        if imm_str.startswith('0x'):
            return int(imm_str, 16)
        # handle decimal with # prefix 
        elif imm_str.startswith('#'):
            return int(imm_str[1:])
        # handle plain decimal 
        else:
            return int(imm_str)
    
    def assemble(self, input_file, output_file):
        # main assembler function - r-type focus
        print(f"Assembling {input_file} -> {output_file}")
        
        try:
            with open(input_file, 'r') as f:
                lines = f.readlines()
            
            # reset machine code
            self.machine_code = []
            
            # process each line
            for line_num, line in enumerate(lines, 1):
                line = line.strip()
                
                # skip empty lines and comments
                if not line or line.startswith(';') or line.startswith('//') or line.startswith('#'):
                    continue
                
                try:
                    machine_code = self.encode_instruction(line)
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
MOVI r1 #5
LSR r1 #5
LSL r1 #1
BNZ r1 #6
BEZ r1 #2
B r4"""
        
        with open("test_r.asm", "w") as f:
            f.write(test_code)
        
        assembler.assemble("test_r.asm", "test_r.bin")