module mux2to1_test_top;

  // interface
  logic x_s, y_s, s_s, m_s, m_comb_s;

  // test program
  test test_01 (
    .m_tb      (m_s),
    .m_comb_tb (m_comb_s),
    .x_tb      (x_s),
    .y_tb      (y_s),
    .s_tb      (s_s)
  );

  // DUT (Design Under Test) or RTL
  mux2to1 mux2to1_00 (
    .x (x_s),   // data_in_0
    .y (y_s),   // data_in_1
    .s (s_s),   // select signal
    .m (m_s)    // s=0 -> m = x; s=1 -> m=y
  );

  mux2to1_comb mux2to1_comb_00 (
    .x (x_s),
    .y (y_s),
    .s (s_s),
    .m (m_comb_s)
  );

  // dump waveform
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
