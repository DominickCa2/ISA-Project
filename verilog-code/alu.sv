// alu module
module alu(
  input[7:0] data1, 
             data2, 
  input[2:0] funct, 
  input      carry_in, 
  output logic[7:0] data_out,
  output logic      carry_out);

  logic[8:0] result; // extra bit for carry_out

  always_comb begin
    // Default assignments to prevent latches
    result = 9'b0;
    data_out = 8'b0;
    carry_out = 1'b0;
    
    case (funct)
      'b000: begin
        // add - support carry_in for multi-precision
        result = data1 + data2 + carry_in;
        data_out = result[7:0];
        carry_out = result[8];
        end
      'b001: begin
        // and
        data_out = data1 & data2;
        carry_out = 1'b0;  // and doesn't produce carry
        end
      'b010: begin
        // xor
        data_out = data1 ^ data2;
        carry_out = 1'b0;  // xor doesn't produce carry
        end
      'b011: begin
        // slt
        if (data1 < data2)
          data_out = 8'd1;
        else
          data_out = 8'd0;
        carry_out = 1'b0;  // slt doesn't produce carry
        end
      'b100: begin
        // movi
        data_out = data2;
        carry_out = 1'b0;  // movi doesn't produce carry
        end
      'b101: begin
        // move
        data_out = data1;
        carry_out = 1'b0;  // move doesn't produce carry
        end
      'b110: begin
        // lsr
        data_out = data1 >> data2[2:0];  // use lower 3 bits for shift
        carry_out = 1'b0;  // lsr doesn't produce carry
        end
      'b111: begin
        // lsl
        data_out = data1 << data2[2:0];  // use lower 3 bits for shift
        carry_out = 1'b0;  // lsl doesn't produce carry
        end
    endcase
  end
endmodule