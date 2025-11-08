// instruction memory module
module instruction_mem(
  input [9:0] addr, // 10 bit addr, can change later if needed
  output[8:0] dat_out);
  // read only - no write enable needed

  // initialize with nops to prevent x's during simulation
  logic[8:0] core[256] = '{default: 9'b0};

  assign dat_out = core[addr];

endmodule
