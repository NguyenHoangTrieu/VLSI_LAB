// 1-bit full adder (circuit of Task 4-1: s = a^b^ci ; co = (a^b) ? ci : b)
module fa (
  input  logic a,
  input  logic b,
  input  logic ci,
  output logic s,
  output logic co
);
  logic axb;
  assign axb = a ^ b;
  assign s   = axb ^ ci;
  assign co  = (axb == 1'b1) ? ci : b;
endmodule : fa
