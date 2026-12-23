module mult4x4_fa (
  input  logic [3:0] a,
  input  logic [3:0] b,
  output logic [7:0] p
);
  logic [3:0] pp0, pp1, pp2, pp3;
  logic [3:0] x1, x2, x3;
  logic [3:0] s1, s2, s3;
  logic [3:0] ci1, ci2, ci3;
  logic [3:0] co1, co2, co3;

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
