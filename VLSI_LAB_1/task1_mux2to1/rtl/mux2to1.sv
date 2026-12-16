// Lab1 - Task 1 (Method 1): 2-to-1 multiplexer using assign
// s=0 -> m=x ; s=1 -> m=y
module mux2to1 (
  input  logic x,   // data_in_0
  input  logic y,   // data_in_1
  input  logic s,   // select
  output logic m
);
  assign m = (s == 1'b1) ? y : x;
endmodule : mux2to1
