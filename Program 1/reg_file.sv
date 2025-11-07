// reg file module
module reg_file(
  input       clk,
              wen,
  input [2:0] raddr,
  input [2:0] waddr,
  input [7:0] dat_in,
  output[7:0] dat_out1, 
  output[7:0] dat_out2);

  // I think we can do this with just combinational logic?
  logic[7:0] core[8]; // we have eight 8-bit registers

  // Writes might have to be sequential but im not really sure yet
  if (wen) begin
    core[waddr] = dat_in;
  end

  dat_out1 = core[0]; // read out r0 by default
  dat_out2 = core[raddr];

endmodule
