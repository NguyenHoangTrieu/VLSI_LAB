module simple_proc_test_top;
  parameter CYC      = 10;
  parameter HALF_CYC = CYC / 2;

  logic             clk_s = 1'b0;
  logic             rst_n_s, run_s, done_s;
  logic [15:0]      din_s, buswires_s;
  logic [7:0][15:0] regs_s;

  always #(HALF_CYC) clk_s = ~clk_s;

  assign regs_s = DUT.u_dp.r;     // r0..r7, only for checking

  test test_01 (
    .clk         (clk_s),
    .done_tb     (done_s),
    .buswires_tb (buswires_s),
    .regs_tb     (regs_s),
    .rst_n_tb    (rst_n_s),
    .run_tb      (run_s),
    .din_tb      (din_s)
  );

  simple_proc DUT (
    .clk      (clk_s),
    .rst_n    (rst_n_s),
    .din      (din_s),
    .run      (run_s),
    .done     (done_s),
    .buswires (buswires_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("simple_proc.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("simple_proc.vcd");
    $dumpvars;
`endif
    #5000000 $display("TEST FAILED: timeout");
    $finish;
  end
endmodule : simple_proc_test_top
