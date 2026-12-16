module counter4_test_top;

  logic       clk_s = 1'b0;
  logic       rst_n_s;
  logic [3:0] count_s;

  // 100 MHz clock
  always #5 clk_s = ~clk_s;

  test test_01 (
    .clk      (clk_s),
    .count_tb (count_s),
    .rst_n_tb (rst_n_s)
  );

  counter4 counter4_00 (
    .clk   (clk_s),
    .rst_n (rst_n_s),
    .count (count_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("counter4.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("counter4.vcd");
    $dumpvars;
`endif
    #1000 $finish;
  end

endmodule : counter4_test_top
