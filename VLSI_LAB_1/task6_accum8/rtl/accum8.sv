// Lab1 - Task 6: 8-bit accumulator  S[7:0] = S[7:0] + A[7:0]
// Registers: a_r (input register), s (accumulator), carry, overflow (flag registers).
// Overflow is for signed (2's complement) numbers, carry is for unsigned numbers.
module accum8 (
  input  logic       clk,
  input  logic       rst_n,
  input  logic [7:0] a,
  output logic [7:0] s,
  output logic       carry,
  output logic       overflow
);
  logic [7:0] a_r;          // registered input A
  logic [7:0] s_b;          // adder result (before the S register)
  logic       carry_b;      // adder carry out (before the carry register)
  logic       overflow_b;   // overflow logic output (before the overflow register)

  assign {carry_b, s_b} = {1'b0, a_r} + {1'b0, s};
  assign overflow_b     = (a_r[7] ~^ s[7]) & (a_r[7] ^ s_b[7]);

  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) begin
      a_r      <= 8'd0;
      s        <= 8'd0;
      carry    <= 1'b0;
      overflow <= 1'b0;
    end else begin
      a_r      <= a;
      s        <= s_b;
      carry    <= carry_b;
      overflow <= overflow_b;
    end
  end
endmodule : accum8
