// reg file module
module reg_file(
  input       clk,
              wen,
  input [2:0] raddr,
  input [2:0] waddr,
  input [7:0] dat_in,
  output logic[7:0] dat_out1, 
                    dat_out2);

  logic[7:0] core[8]; // we have eight 8-bit registers


  // Make writes sequential 
  // Not sure if write will happen before next reg file read
  always_ff @(posedge clk) begin
    if (wen) begin
      core[waddr] <= dat_in;
    end
  end

  assign dat_out1 = core[0];      // read out r0 by default
  assign dat_out2 = core[raddr]; // read other register

endmodule
