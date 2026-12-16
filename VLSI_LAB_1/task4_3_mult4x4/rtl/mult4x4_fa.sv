// Lab1 - Task 4-3 (Method 1): 4x4 array multiplier using AND gates + 1-bit full adders (FA)
// p = a * b ; a, b: 4-bit unsigned, p: 8-bit  (3 rows x 4 FA, as in the lab guide figure)
// Row r (r=1..3) adds the partial product (a & {4{b[r]}}) to the running sum of the previous row.
module mult4x4_fa (
  input  logic [3:0] a,
  input  logic [3:0] b,
  output logic [7:0] p
);
  logic [3:0] pp0, pp1, pp2, pp3;   // partial products
  logic [3:0] x1, x2, x3;           // running sum fed into row 1/2/3
  logic [3:0] s1, s2, s3;           // sum outputs of row 1/2/3
  // ripple carries are bit-wise dependent inside one vector: not a real loop
  /* verilator lint_off UNOPTFLAT */
  logic [3:0] ci1, ci2, ci3;        // carry into each FA of row 1/2/3 (bit 0 = 0)
  logic [3:0] co1, co2, co3;        // carry out of each FA of row 1/2/3
  /* verilator lint_on UNOPTFLAT */

  assign pp0 = a & {4{b[0]}};
  assign pp1 = a & {4{b[1]}};
  assign pp2 = a & {4{b[2]}};
  assign pp3 = a & {4{b[3]}};

  assign x1 = {1'b0,   pp0[3:1]};
  assign x2 = {co1[3], s1[3:1]};
  assign x3 = {co2[3], s2[3:1]};

  assign ci1 = {co1[2:0], 1'b0};
  assign ci2 = {co2[2:0], 1'b0};
  assign ci3 = {co3[2:0], 1'b0};

  genvar k;
  generate
    for (k = 0; k < 4; k++) begin : g_col
      fa u_fa_r1 (.a(x1[k]), .b(pp1[k]), .ci(ci1[k]), .s(s1[k]), .co(co1[k]));
      fa u_fa_r2 (.a(x2[k]), .b(pp2[k]), .ci(ci2[k]), .s(s2[k]), .co(co2[k]));
      fa u_fa_r3 (.a(x3[k]), .b(pp3[k]), .ci(ci3[k]), .s(s3[k]), .co(co3[k]));
    end
  endgenerate

  assign p = {co3[3], s3[3:1], s3[0], s2[0], s1[0], pp0[0]};
endmodule : mult4x4_fa
