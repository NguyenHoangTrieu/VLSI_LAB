module mult4x4_test_top;

  logic [3:0] a_s, b_s;
  logic [7:0] p_fa_s, p_addn_s;

  test test_01 (
    .p_fa_tb   (p_fa_s),
    .p_addn_tb (p_addn_s),
    .a_tb      (a_s),
    .b_tb      (b_s)
  );

  mult4x4_fa   mult4x4_fa_00   (.a(a_s), .b(b_s), .p(p_fa_s));
  mult4x4_addn mult4x4_addn_00 (.a(a_s), .b(b_s), .p(p_addn_s));

  initial begin
`ifdef VCS
    $fsdbDumpfile("mult4x4.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("mult4x4.vcd");
    $dumpvars;
`endif
    #3000 $finish;
  end

endmodule : mult4x4_test_top
