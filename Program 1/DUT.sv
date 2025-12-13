// DUT module - full processor implementation for program 2 and 3 testbenches
// This is a copy of top_level to work with test_bench_prod2 and test_bench_prod3
module DUT(
  input logic  clk,
               reset,
               start,
  output logic done);

  // control signals
  logic     mem_write;   // datamem write enable
  logic     mem_read;    // datamem read enable
  logic     reg_write;   // reg file write enable

  // accumulator architecture - r0 is accumulator
  logic[7:0] data1;      // 1st data read (r0 by default)
  logic[7:0] data2_reg;  // 2nd data read from reg file
  logic[7:0] data2;      // 2nd alu operand (muxed)
  logic[7:0] dm_addr;    // datamem address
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
  logic      done_flag;   // halt instruction flag
  logic      reset_flag;  // Used to detect reset (done in combinational logic cause reset doesn't hold for a whole clock cycle

  // jump lookup table
  logic[9:0] jump_table[16];  // 16 possible jump targets (using 4 bits of index)
  logic[4:0] jump_index;


  // instantiate stuff
  dat_mem dm(
    .clk,
    .wen(mem_write),
    .addr(dm_addr),
    .dat_in(data1),      // write data from accumulator (r0)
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
    .reset,                // reset signal
    .wen(reg_write),       // write enable
    .raddr1(reg_raddr),    // read address 1
    .waddr(reg_waddr),     // write address
    .dat_in(reg_in),       // write value
    .dat_out1(data1),      // read from r0
    .dat_out2(data2_reg)); // read from raddr

  // sequential logic with jump support
  always_ff @(posedge clk) begin
    if (reset_flag == 'b1) begin
      prog_ct <= 'd0;
      // inst is driven by instruction memory, don't assign it here
      // r0 reset via register file
      carry_flag <= 1'b0;     // reset carry flag
    end else if (done_flag == 'b1) begin
      prog_ct <= 'd0;
    end else if (!start) begin
      // program counter with jump support
      case(inst[8:6])
        'b001: begin  // break - unconditional jump
          prog_ct <= jump_table[jump_index];
        end
        'b100: begin  // bez - branch if register equals zero
          // Check r0 if inst[5:3]==0, otherwise check data2_reg
          if (data1 == 'b0)
            prog_ct <= jump_table[jump_index];
          else
            prog_ct <= prog_ct + 'd1;
        end
        'b011: begin  // bnz - branch if register not zero
          // Check r0 if inst[5:3]==0, otherwise check data2_reg
          if ((inst[5:3] == 3'b000 && data1 != 8'd0) || (inst[5:3] != 3'b000 && data2_reg != 8'd0))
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
      /*
      // halt instruction sets done flag
      if (inst[8:6] == 3'b111) begin  // halt opcode
        $display("halt");
        done_flag <= 'b1;
      end
      */
    
  end

  // done signal from halt instruction
  assign done = done_flag;

  // instruction decoder
  always_comb begin
    // default control signals
    mem_write = 'b0;
    reg_write = 'b0;
    mem_read = 'b0;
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

    // mem_out is an output from dat_mem, should NOT be assigned here
    carry_out = 'b0;
    dm_addr = 'b0;

    reset_flag = 'b0;
    done_flag = 'b0;

    // Jump table for multiply program (updated with correct instruction addresses)
    jump_table[0] = 10'd59;   // a_positive
    jump_table[1] = 10'd64;   // check_b_sign
    jump_table[2] = 10'd89;   // b_positive
    jump_table[3] = 10'd92;   // check_c_sign
    jump_table[4] = 10'd114;   // c_positive
    jump_table[5] = 10'd117;   // init_multiply
    jump_table[6] = 10'd132;  // loop_start
    jump_table[7] = 10'd150;  // skip_add
    jump_table[8] = 10'd167;  // no_overflow
    jump_table[9] = 10'd175;  // end_shift
    jump_table[10] = 10'd186; // loop_end 
    jump_table[11] = 10'd210; // loop2_start
    jump_table[12] = 10'd260; // skip_add2
    jump_table[13] = 10'd321;  // loop2_end
    jump_table[14] = 10'd373; // store_result
    jump_table[15] = 10'd394; // halt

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
      // lsr - shift accumulator right by immediate
      'b110: begin
        reg_write = 'b1;
        reg_waddr = 3'b000;   // write result back to accumulator
        reg_in = alu_out;
        funct = inst[8:6];    // lsr function
        data2 = {5'b0, inst[2:0]};   // shift amount (0-7)
        // accumulator is implicit source
      end
      // halt - stop execution and assert done
      'b111: begin
        // No operation needed - done_flag set in sequential block
        // PC will not increment when start goes high
        done_flag = 'b1;
      end
      // load/store operations
      'b010: begin
        reg_raddr = inst[5:3];
        // load
        if (inst[2:0] == 'b000) begin
          reg_write = 'b1;
          mem_read = 'b1;
          dm_addr = data2_reg;
          // address from r0 by default
          reg_in = mem_out;           // datamem output to reg file
        // store
        end else begin
          mem_write = 'b1;
          dm_addr = data2_reg;        // store address from register
          // write data2_reg to memory
        end
      end
      // jump operations using lookup table
      // break - unconditional jump
      'b001: begin
        jump_index = inst[3:0];  // Jump table index from instruction (4 bits)
      end

      // bez - branch if register equals zero
      'b100: begin
        reg_raddr = inst[5:3];  // Register to check for zero
        jump_index = inst[3:0];  // Jump table index from instruction (4 bits)
      end

      // bnz - branch if register not zero
      'b011: begin
        reg_raddr = inst[5:3];  // Register to check for zero
        jump_index = inst[3:0];  // Jump table index from instruction (4 bits)
      end
      
    endcase
    if (reset) begin
      reset_flag = 'b1;
      done_flag = 'b0;
    end 
  end
endmodule
