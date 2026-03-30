// reg file module
module reg_file(
  input       clk,
              reset,  // added back for top-level compatibility
              wen,
  input [2:0] raddr1, // changed back to raddr1 for top-level
  input [2:0] waddr,
  input [7:0] dat_in,
  output logic[7:0] dat_out1, 
                    dat_out2);

  logic[7:0] core[8]; // we have eight 8-bit registers


  // sequential writes with reset support
  always_ff @(posedge clk) begin
    if (reset) begin
      // reset all registers for clean startup
      for (int i = 0; i < 8; i++) begin
        core[i] <= 8'd0;
      end
    end else if (wen) begin
      core[waddr] <= dat_in;
    end
  end

  assign dat_out1 = core[0];      // read out r0 by default
  assign dat_out2 = core[raddr1]; // read other register

endmodule