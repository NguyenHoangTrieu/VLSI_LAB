module proc_ext_test_top;
  parameter CYC      = 10;
  parameter HALF_CYC = CYC / 2;

  logic             pclock_s = 1'b0;
  logic             mclock_s, resetn_s, run_s, done_s;
  logic [4:0]       addr_s;
  logic [15:0]      din_s, buswires_s;
  logic [7:0][15:0] regs_s;

  always #(HALF_CYC) pclock_s = ~pclock_s;

  assign din_s  = DUT.din;                 // only for the log and the waveform
  assign regs_s = DUT.u_proc.u_dp.r;       // r0..r7, only for checking

  test test_01 (
    .pclock      (pclock_s),
    .done_tb     (done_s),
    .addr_tb     (addr_s),
    .din_tb      (din_s),
    .buswires_tb (buswires_s),
    .regs_tb     (regs_s),
    .mclock_tb   (mclock_s),
    .resetn_tb   (resetn_s),
    .run_tb      (run_s)
  );

  proc_ext DUT (
    .mclock   (mclock_s),
    .pclock   (pclock_s),
    .resetn   (resetn_s),
    .run      (run_s),
    .done     (done_s),
    .addr     (addr_s),
    .buswires (buswires_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("proc_ext.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("proc_ext.vcd");
    $dumpvars;
`endif
    #1000000 $display("TEST FAILED: timeout");
    $finish;
  end
endmodule : proc_ext_test_top
