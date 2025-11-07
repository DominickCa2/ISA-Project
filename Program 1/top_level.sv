// top level module
module top_level(
  input        clk, 
               reset, 
               start
  output logic done);

  // control signals
  logic     wr_en;     // datamem write enable
  logic     mem_read;  // datamem read enable
  logic     reg_write; // reg file write enable
  logic     alu_src;   // chooses reg read vs immediate
  logic     branch; 
  // get the rest late r

  // data stuff
  logic[7:0] data1;     // 1st data read (r0 by default)
  logic[7:0] data2;     // 2nd data read from reg file
  logic[7:0] dat_out;   // read out from ALU

  // other data stuff
  logic[7:0] max = 'd0;
  logic[7:0] min = 'd8;

  logic[9:0] prog_ct;   // program counter
  logic[8:0] inst;        // instruction (decoded from instruction mem)
  logic[2:0] reg_re_addr;  // register address in reg file
  logic[7:0] reg_in;    // value we want to write to reg file
  logic[2:0] funct;     // function for the ALU

  logic      carry_in; 
  logic      carry_out;
  logic      reg_write;
  

  // instantiate stuff
  data_mem dm1(
    .clk, 
    .wen(wr_en), 
    .addr, 
    .dat_in(data1),     // only writes to datamem from r0
    .dat_out);

  instruction_mem inst_mem(
    .addr(prog_ct), 
    .dat_out(inst));

  alu alu1(
    .data1, 
    .data2, 
    .funct, 
    .carry_in, 
    .data_out, 
    .carry_out);

  reg_file reg_f(
    .clk, 
    .wen(reg_write), 
    .re_addr(reg_addr),   // read address
    .wr_addr(
    .dat_in(reg_in), 
    .dat_out1(data1), 
    .dat_out2(data2));

  always_ff @(posedge clk) begin
    if (reset) 
      prog_ct <= d'0;
    else if (!start) prog_ct <= proj_ct + 'd1;

  // Decode instructions
  always_comb begin
    // Handle R type
    if (inst[8:6] == 'b000) begin
      funct = inst[2:0];
      reg_addr = inst[5:3];
      case(inst[2:0]) 
        wr_en = 'b1;
        'b000: begin
                 
               end

      endcase
    end
  end


endmodule
