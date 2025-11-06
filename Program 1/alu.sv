// alu module
module alu(
  input[7:0]  data1, 
              data2, 
  input[2:0]  funct, 
  input       carry_in, 
  output[7:0] data_out,
  output      carry_out);

  logic[8:0] result; // extra bit for carry_out

  case (funct)
    'b000: begin
      // ADD
      result = data1 + data2;
      data_out = result[7:0];
      carry_out = result[8];
      end
    'b001: begin
      // AND
      data_out = data1 & data2;
      end
    'b010: begin
      // XOR
      data_out = data1 ^ data2;
      end
    'b011: begin
      // SLT
      if (data1 < data2)
        data_out = 1;
      else
        data_out = 0;
      end
    'b101: begin
      // MOVE
      // Actually we probably don't have to go through the ALU for this
      end
    'b110: begin
      // LSR
      data_out = data1 >> data2;
      end
    'b111: begin
      // LSL
      data_out = data1 << data2;
      end
  endcase

endmodule
