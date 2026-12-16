// Lab1 - Task 2 (Method 2): 4-to-1 multiplexer using a bit-select on a vector
module mux4to1_idx (
  input  logic       d0,
  input  logic       d1,
  input  logic       d2,
  input  logic       d3,
  input  logic [1:0] s,
  output logic       m
);
  logic [3:0] d;
  assign d = {d3, d2, d1, d0};
  assign m = d[s];
endmodule : mux4to1_idx
