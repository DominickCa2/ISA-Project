// top level module
module top_level(
  input        clk, 
               reset, 
               start
  output logic done);

  // control signals
  logic     mem_write;   // datamem write enable
  logic     mem_read;    // datamem read enable
  logic     reg_write;   // reg file write enable
  logic     alu_src;     // chooses reg read vs immediate
  logic     branch; 
  // get the rest later

  // ALU stuff
  logic[7:0] data1;      // 1st data read (r0 by default)
  logic[7:0] data2;      // 2nd data read from reg file
  logic[7:0] data3;      // 3rd data read - only used for branches
  logic[7:0] alu_out;    // read out from ALU

  // other data stuff
  logic[7:0] max = 'd0;
  logic[7:0] min = 'd8;

  logic[9:0] prog_ct;    // program counter
  logic[8:0] inst;       // instruction (decoded from instruction mem)
  logic[2:0] reg_raddr1; // register to read from
  logic[2:0] reg_raddr2; 
  logic[2:0] reg_waddr;  // register to write to
  logic[7:0] reg_in;     // value we want to write to reg file
  logic[2:0] funct;      // function for the ALU

  // Datamem stuff
  logic[7:0] mem_out;    // datamem output (LOAD)

  logic      carry_in; 
  logic      carry_out;
  logic      reg_write;
  

  // instantiate stuff
  data_mem dm1(
    .clk, 
    .wen(mem_write), 
    .addr(data1),        // By default we take the address from r0
    .dat_in(data2),      // Write data from data2 reg
    .dat_out(mem_out));

  instruction_mem inst_mem(
    .addr(prog_ct), 
    .dat_out(inst));

  alu alu1(
    .data1, 
    .data2, 
    .funct, 
    .carry_in, 
    .data_out(alu_out), 
    .carry_out);

  reg_file reg_f(
    .clk, 
    .wen(reg_write),       // write enable
    .raddr1(reg_raddr1),   // read address
    .raddr2(reg_raddr2),
    .wr_addr(reg_waddr),   // write address
    .dat_in(reg_in),       // write value
    .dat_out1(data1),      // read from r0
    .dat_out2(data2);     // read other reg
    .dat_out3(data3));

  always_ff @(posedge clk) begin
    if (reset) 
      prog_ct <= d'0;
    else if (!start) prog_ct <= proj_ct + 'd1;
  end

  // Decode instructions
  always_comb begin
    // Set control signals to zero
    mem_write = 'b0;
    reg_write = 'b0;
    alu_src = 'b0;
    branch = 'b0;
    mem_read = 'b0;
    carry_in = 'b0;

    // Set default registers
    reg_waddr = 'b0;
    reg_raddr1 = 'b0;
    reg_raddr2 = 'b0;

    // TODO: Have a mux to handle alu_src
    case(inst[8:6])
      // Handle R type
      'b000: begin
        funct = inst[2:0];
        reg_write = 'b1;      // All R types write to reg file
        reg_in = alu_out;     // Write ALU output to register
        // Handle MOVE operation
        if (funct == 'b101) begin
          reg_waddr = inst[5:3];
        end else begin
          reg_raddr1 = inst[5:3];
        end
      end 
      // Handle I type (MOVI, LSR, LSL)
      // MOVI
      'b101: begin
        reg_write = 'b1;
        reg_in = alu_out;  
        data2 = {2'b00, inst[5:0]};  // Sign extended immediate (assume unsigned for now)
        funct = 'b100;
      end
      // LSR/LSL
      'b110, 'b111: begin
        reg_write = 'b1;
        reg_in = alu_out;
        reg_raddr1 = inst[5:3];
        funct = inst[8:6];
        data2 = {5'b0, inst[2:0]};   // Shift amount is unsigned
      end
      // LOAD/STORE (not done yet)
      'b010: begin
        reg_raddr1 = inst[5:3];
        // LOAD
        if (inst[2:0] == 'b000) begin
          mem_read = 'b1;
          reg_write = 'b1;
          // We already read address from r0 by default
          reg_in = mem_out;           // datamem output -> write to reg file
        // STORE
        end else begin
          mem_write = 'b1;
          // We already write data2 to memory by default
          // I guess this is all we have to do?
        end
      end
      // BREAK
      // TODO: Make breaks work with lookup table
      // Simple break
      'b101: 
        reg_raddr1 = inst[5:3];
        // add something like lut[reg_raddr2] -> lut_out
        // prog_ct = lut_out
      // BEZ
      'b100: 
        reg_raddr1 = inst[5:3];
        reg_raddr2 = inst[2:0];
        // Could also use a mux here
        if (data2 == data3) begin
          // TODO: prog_ct = lut[data1]
        end
      // BNZ (pretty much copypaste)
      'b011: 
        reg_raddr1 = inst[5:3];
        reg_raddr2 = inst[2:0];
        // Could also use a mux here
        if (data2 != data3) begin
          // TODO: prog_ct = lut[data1]
        end
    endcase
  end
endmodule
