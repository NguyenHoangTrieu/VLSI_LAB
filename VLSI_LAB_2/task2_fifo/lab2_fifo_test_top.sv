`include "global_def.sv"

module lab2_fifo_test_top;
  parameter CYC      = 10;
  parameter HALF_CYC = CYC / 2;

  logic              clk_s = 1'b0;
  logic              rst_n_s, req_w_n_s, req_r_n_s, data_r_a_s, fifo_full_s, fifo_empty_s;
  logic [`width-1:0] data_w_s, data_r_s;

  always #(HALF_CYC) clk_s = ~clk_s;

  test test_01 (
    .clk           (clk_s),
    .data_r_tb     (data_r_s),
    .data_r_a_tb   (data_r_a_s),
    .fifo_full_tb  (fifo_full_s),
    .fifo_empty_tb (fifo_empty_s),
    .rst_n_tb      (rst_n_s),
    .req_w_n_tb    (req_w_n_s),
    .data_w_tb     (data_w_s),
    .req_r_n_tb    (req_r_n_s)
  );

  lab2_fifo DUT (
    .clk        (clk_s),
    .rst_n      (rst_n_s),
    .req_w_n    (req_w_n_s),
    .data_w     (data_w_s),
    .req_r_n    (req_r_n_s),
    .data_r     (data_r_s),
    .data_r_a   (data_r_a_s),
    .fifo_full  (fifo_full_s),
    .fifo_empty (fifo_empty_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("lab2_fifo.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("lab2_fifo.vcd");
    $dumpvars;
`endif
    #1000000 $display("TEST FAILED: timeout");
    $finish;
  end
endmodule : lab2_fifo_test_top
