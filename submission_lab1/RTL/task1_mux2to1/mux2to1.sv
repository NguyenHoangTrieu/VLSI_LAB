module mux2to1 (
  input  logic x,
  input  logic y,
  input  logic s,
  output logic m
);
  assign m = (s == 1'b1) ? y : x;
endmodule : mux2to1
