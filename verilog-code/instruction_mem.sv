// instruction memory module
module instruction_mem(
  input [9:0] addr, // Make addr 10 bit for now, can change later if we need more space
  output[8:0] dat_out);
  // Will be read only - don't need wr_en stuff

  logic[8:0] core[256]; // Probably will need more than 256

  assign dat_out = core[addr];

endmodule
