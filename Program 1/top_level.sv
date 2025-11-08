// top level module
module top_level(
  input        clk, 
               reset, 
               start,
  input [9:0]  end_addr,    // programmable end address  
  output logic done);

  // control signals
  logic     mem_write;   // datamem write enable
  logic     mem_read;    // datamem read enable
  logic     reg_write;   // reg file write enable

  // accumulator architecture - r0 is accumulator
  logic[7:0] data1;      // 1st data read (r0 by default)
  logic[7:0] data2_reg;  // 2nd data read from reg file
  logic[7:0] data2;      // 2nd alu operand (muxed)
  // removed data3 for 2-port compliance
  logic[7:0] alu_out;    // read out from alu

  // program counter and instruction signals

  logic[9:0] prog_ct;    // program counter
  logic[8:0] inst;       // instruction (decoded from instruction mem)
  logic[2:0] reg_raddr; // register to read from
  // removed reg_raddr2 for 2-port compliance 
  logic[2:0] reg_waddr;  // register to write to
  logic[7:0] reg_in;     // value we want to write to reg file
  logic[2:0] funct;      // function for the alu

  // datamem stuff
  logic[7:0] mem_out;    // datamem output (load)

  logic      carry_in; 
  logic      carry_out;
  logic      carry_flag;  // carry flag for multi-precision arithmetic
  
  // jump lookup table
  logic[9:0] jump_table[8];  // 8 possible jump targets
  logic[2:0] jump_index;
  
  // programmable done flag control
  

  // instantiate stuff
  dat_mem dm1(
    .clk, 
    .wen(mem_write), 
    .ren(mem_read),
    .addr(data1),        // address from r0 by default
    .dat_in(data2_reg),  // write data from data2_reg
    .dat_out(mem_out));

  instruction_mem inst_mem(
    .addr(prog_ct), 
    .dat_out(inst));

  alu alu1(
    .data1(data1),        // use r0 (data1) as accumulator
    .data2, 
    .funct, 
    .carry_in, 
    .data_out(alu_out), 
    .carry_out);

  reg_file reg_f(
    .clk, 
    .reset,                // reset signal for accumulator
    .wen(reg_write),       // write enable
    .raddr(reg_raddr),   // read address 1
    .waddr(reg_waddr),     // write address
    .dat_in(reg_in),       // write value
    .dat_out1(data1),      // read from r0
    .dat_out2(data2_reg)); // read from raddr

  // sequential logic with jump support
  always_ff @(posedge clk) begin
    if (reset) begin
      prog_ct <= 'd0;
      // r0 reset via register file
      carry_flag <= 1'b0;     // reset carry flag
    end else if (!start) begin
      // program counter with jump support
      case(inst[8:6])
        'b001: begin  // break - unconditional jump
          prog_ct <= jump_table[jump_index];
        end
        'b100: begin  // bez - branch if register equals zero
          if (data2_reg == 8'd0)
            prog_ct <= jump_table[jump_index];
          else
            prog_ct <= prog_ct + 'd1;
        end
        'b011: begin  // bnz - branch if register not zero
          if (data2_reg != 8'd0)
            prog_ct <= jump_table[jump_index];
          else
            prog_ct <= prog_ct + 'd1;
        end
        default: begin  // normal increment
          prog_ct <= prog_ct + 'd1;
        end
      endcase
      
      // r0 updated automatically via register file write
      
      // update carry flag for multi-precision
      if (funct == 3'b000) begin  // add operation updates carry
        carry_flag <= carry_out;
      end
    end
  end
  
  // automatic done flag
  assign done = (prog_ct >= end_addr);
  
  // initialize jump lookup table
  initial begin
    jump_table[0] = 10'd20;  // label0 address
    jump_table[1] = 10'd35;  // label1 address  
    jump_table[2] = 10'd50;  // label2 address
    jump_table[3] = 10'd65;  // label3 address
    jump_table[4] = 10'd80;  // label4 address
    jump_table[5] = 10'd95;  // label5 address
    jump_table[6] = 10'd110; // label6 address
    jump_table[7] = 10'd125; // label7 address
  end

  // instruction decoder
  always_comb begin
    // default control signals
    mem_write = 'b0;
    reg_write = 'b0;
    carry_in = carry_flag;  // use stored carry flag

    // default register addresses
    reg_waddr = 'b0;
    reg_raddr = 'b0;
    // raddr2 removed for 2-port compliance
    
    // default values to prevent latches
    funct = 3'b000;
    reg_in = 8'b0;
    data2 = data2_reg;  // default to register file output
    jump_index = 3'b000;

    // todo: add mux for alu_src
    case(inst[8:6])
      // accumulator-based r-type operations
      'b000: begin
        funct = inst[2:0];
        reg_write = 'b1;      // all r-types write to accumulator
        reg_waddr = 3'b000;   // write to accumulator (r0)
        reg_in = alu_out;     // alu output to accumulator
        // Handle move operation
        if (funct == 'b101) begin
          reg_waddr = inst[5:3];
        end else begin
          reg_raddr = inst[5:3];
        end
        // accumulator is implicit first operand (already connected to alu)
      end 
      // accumulator immediate operations
      // move immediate to accumulator
      'b101: begin
        reg_write = 'b1;
        reg_waddr = 3'b000;   // write to accumulator
        reg_in = {2'b00, inst[5:0]};  
        data2 = {2'b00, inst[5:0]};  // zero-extended immediate
        funct = 'b100;        // use movi function in alu
      end
      // accumulator shift operations
      // lsr/lsl - shift accumulator by immediate
      'b110, 'b111: begin
        reg_write = 'b1;
        reg_waddr = 3'b000;   // write result back to accumulator
        reg_in = alu_out;
        funct = inst[8:6];    // lsr or lsl function
        data2 = {5'b0, inst[2:0]};   // shift amount (0-7)
        // accumulator is implicit source
      end
      // load/store operations
      'b010: begin
        reg_raddr = inst[5:3];
        // load
        if (inst[2:0] == 'b000) begin
          reg_write = 'b1;
          mem_read = 'b1;
          // address from r0 by default
          reg_in = mem_out;           // datamem output to reg file
        // store
        end else begin
          mem_write = 'b1;
          // write data2_reg to memory
        end
      end
      // jump operations using lookup table
      // break - unconditional jump
      'b001: begin
        jump_index = inst[2:0];  // Jump table index from instruction
      end
      
      // bez - branch if register equals zero
      'b100: begin
        reg_raddr = inst[5:3];  // Register to check for zero
        jump_index = inst[2:0];  // Jump table index from instruction
      end
      
      // bnz - branch if register not zero
      'b011: begin
        reg_raddr = inst[5:3];  // Register to check for zero
        jump_index = inst[2:0];  // Jump table index from instruction
      end
    endcase
  end
endmodule
