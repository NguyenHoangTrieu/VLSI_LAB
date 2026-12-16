// Lab1 - Task 1 (Method 2): 2-to-1 multiplexer using always_comb + case
module mux2to1_comb (
  input  logic x,
  input  logic y,
  input  logic s,
  output logic m
);
  always_comb begin
    case (s)
      1'b0:    begin m = x;   end
      1'b1:    begin m = y;   end
      default: begin m = 1'bx; end
    endcase
  end
endmodule : mux2to1_comb
