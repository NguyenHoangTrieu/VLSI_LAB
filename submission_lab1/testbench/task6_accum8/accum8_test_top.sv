module accum8_test_top;

  logic       clk_s = 1'b0;
  logic       rst_n_s, carry_s, overflow_s;
  logic [7:0] a_s, s_s;

  always #5 clk_s = ~clk_s;

  test test_01 (
    .clk         (clk_s),
    .s_tb        (s_s),
    .carry_tb    (carry_s),
    .overflow_tb (overflow_s),
    .rst_n_tb    (rst_n_s),
    .a_tb        (a_s)
  );

  accum8 accum8_00 (
    .clk      (clk_s),
    .rst_n    (rst_n_s),
    .a        (a_s),
    .s        (s_s),
    .carry    (carry_s),
    .overflow (overflow_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("accum8.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("accum8.vcd");
    $dumpvars;
`endif
    #20000 $finish;
  end

endmodule : accum8_test_top
