module mux2to1_test_top;

  logic x_s, y_s, s_s, m_s, m_comb_s;

  test test_01 (
    .m_tb      (m_s),
    .m_comb_tb (m_comb_s),
    .x_tb      (x_s),
    .y_tb      (y_s),
    .s_tb      (s_s)
  );

  mux2to1 mux2to1_00 (
    .x (x_s),
    .y (y_s),
    .s (s_s),
    .m (m_s)
  );

  mux2to1_comb mux2to1_comb_00 (
    .x (x_s),
    .y (y_s),
    .s (s_s),
    .m (m_comb_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("mux2to1.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("mux2to1.vcd");
    $dumpvars;
`endif
    #500 $finish;
  end

endmodule : mux2to1_test_top
