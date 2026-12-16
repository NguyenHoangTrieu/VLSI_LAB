// Lab1 - Task 4-3 (Method 2): 4x4 array multiplier using AND gates + three 4-bit adders
module mult4x4_addn (
  input  logic [3:0] a,
  input  logic [3:0] b,
  output logic [7:0] p
);
  logic [3:0] pp0, pp1, pp2, pp3;
  logic [3:0] s1, s2, s3;
  logic       co1, co2, co3;

  assign pp0 = a & {4{b[0]}};
  assign pp1 = a & {4{b[1]}};
  assign pp2 = a & {4{b[2]}};
  assign pp3 = a & {4{b[3]}};

  assign p[0] = pp0[0];

  adder_nbit #(.N(4)) u_add1 (.a({1'b0, pp0[3:1]}), .b(pp1), .ci(1'b0), .s(s1), .co(co1));
  assign p[1] = s1[0];

  adder_nbit #(.N(4)) u_add2 (.a({co1, s1[3:1]}),   .b(pp2), .ci(1'b0), .s(s2), .co(co2));
  assign p[2] = s2[0];

  adder_nbit #(.N(4)) u_add3 (.a({co2, s2[3:1]}),   .b(pp3), .ci(1'b0), .s(s3), .co(co3));
  assign p[7:3] = {co3, s3};
endmodule : mult4x4_addn
