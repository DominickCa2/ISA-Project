// program counter module
module program_counter(
  input       clk,
              init,
  input[7:0]  branch_amt, // 1 by default
  output[7:0] dest);
  // still not really sure what args we're going to use

  logic[7:0] pc_value; // this is the program counter address
  // not really sure how many bits to use for this

  always_ff @(posedge clk)
    if (init)
      pc_value <= 0;
    else begin
      dest <= pc_value + branch_amt;
      pc_value <= pc_value + branch_amt;
    end

endmodule
