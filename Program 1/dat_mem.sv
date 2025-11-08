// data memory module
module dat_mem(
  input       clk,
              wen,    // write enable
              ren,    // read enable
  input [7:0] addr,
              dat_in,
  output logic[7:0] dat_out);

  logic[7:0] core[256];

  always_ff @(posedge clk)
	if(wen) core[addr] <= dat_in;

  always_comb begin
    dat_out = 'b0;
    if (ren) begin
      dat_out = core[addr];
    end
  end
endmodule
