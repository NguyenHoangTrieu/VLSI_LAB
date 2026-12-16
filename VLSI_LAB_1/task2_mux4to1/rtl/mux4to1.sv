// Lab1 - Task 2 (Method 1): 4-to-1 multiplexer using always_comb + case
module mux4to1 (
  input  logic       d0,
  input  logic       d1,
  input  logic       d2,
  input  logic       d3,
  input  logic [1:0] s,
  output logic       m
);
  always_comb begin
    case (s)
      2'b00:   begin m = d0;   end
      2'b01:   begin m = d1;   end
      2'b10:   begin m = d2;   end
      2'b11:   begin m = d3;   end
      default: begin m = 1'bx; end
    endcase
  end
endmodule : mux4to1
