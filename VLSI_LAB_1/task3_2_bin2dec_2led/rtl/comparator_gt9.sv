// z = 1 when v > 9 (v is a 4-bit unsigned number)
module comparator_gt9 (
  input  logic [3:0] v,
  output logic       z
);
  assign z = (v > 4'd9);
endmodule : comparator_gt9
