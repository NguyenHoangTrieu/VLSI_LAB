module adder4_test_top;

  logic [3:0] a_s, b_s, s_s, s_fa_s;
  logic       cin_s, cout_s, cout_fa_s;

  test test_01 (
    .s_fa_tb    (s_fa_s),
    .cout_fa_tb (cout_fa_s),
    .s_tb       (s_s),
    .cout_tb    (cout_s),
    .a_tb       (a_s),
    .b_tb       (b_s),
    .cin_tb     (cin_s)
  );

  adder4_fa adder4_fa_00 (.a(a_s), .b(b_s), .cin(cin_s), .s(s_fa_s), .cout(cout_fa_s));
  adder4    adder4_00    (.a(a_s), .b(b_s), .cin(cin_s), .s(s_s),    .cout(cout_s));

  initial begin
`ifdef VCS
    $fsdbDumpfile("adder4.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("adder4.vcd");
    $dumpvars;
`endif
    #6000 $finish;
  end

endmodule : adder4_test_top
