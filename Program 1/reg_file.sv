// reg file module
module reg_file(
  input       clk,
              wen,
  input [2:0] addr,
  input [7:0] dat_in,
  output[7:0] dat_out);

  // I think we can do this with just combinational logic?
  logic[7:0] core[8]; // we have eight 8-bit registers

  if (wen) begin
    core[addr] = dat_in;
  end

  dat_out = core[addr];

endmodule
