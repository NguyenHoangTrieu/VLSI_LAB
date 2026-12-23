module mux4to1_test_top;

  logic       d0_s, d1_s, d2_s, d3_s, m_s, m_idx_s;
  logic [1:0] s_s;

  test test_01 (
    .m_tb     (m_s),
    .m_idx_tb (m_idx_s),
    .d0_tb    (d0_s),
    .d1_tb    (d1_s),
    .d2_tb    (d2_s),
    .d3_tb    (d3_s),
    .s_tb     (s_s)
  );

  mux4to1 mux4to1_00 (
    .d0 (d0_s), .d1 (d1_s), .d2 (d2_s), .d3 (d3_s),
    .s  (s_s),
    .m  (m_s)
  );

  mux4to1_idx mux4to1_idx_00 (
    .d0 (d0_s), .d1 (d1_s), .d2 (d2_s), .d3 (d3_s),
    .s  (s_s),
    .m  (m_idx_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("mux4to1.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("mux4to1.vcd");
    $dumpvars;
`endif
    #1000 $finish;
  end

endmodule : mux4to1_test_top
