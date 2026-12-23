module fsm_seq_test_top;

  logic clk_s = 1'b0;
  logic rst_n_s, w_s, z_s;

  always #5 clk_s = ~clk_s;

  test test_01 (
    .clk      (clk_s),
    .z_tb     (z_s),
    .rst_n_tb (rst_n_s),
    .w_tb     (w_s)
  );

  fsm_seq fsm_seq_00 (
    .clk   (clk_s),
    .rst_n (rst_n_s),
    .w     (w_s),
    .z     (z_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("fsm_seq.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("fsm_seq.vcd");
    $dumpvars;
`endif
    #50000 $finish;
  end

endmodule : fsm_seq_test_top
