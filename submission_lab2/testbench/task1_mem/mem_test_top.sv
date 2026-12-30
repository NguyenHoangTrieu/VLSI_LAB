`include "global_def.sv"

module mem_test_top;
  parameter CYC      = 10;
  parameter HALF_CYC = CYC / 2;

  logic                   clk_s = 1'b0;
  logic                   rst_n_s, en_w_n_s, en_r_n_s, data_r_a_s;
  logic [`addr_width-1:0] addr_w_s, addr_r_s;
  logic [`width-1:0]      data_w_s, data_r_s;

  always #(HALF_CYC) clk_s = ~clk_s;

  test test_01 (
    .clk         (clk_s),
    .data_r_a_tb (data_r_a_s),
    .data_r_tb   (data_r_s),
    .rst_n_tb    (rst_n_s),
    .en_w_n_tb   (en_w_n_s),
    .addr_w_tb   (addr_w_s),
    .data_w_tb   (data_w_s),
    .en_r_n_tb   (en_r_n_s),
    .addr_r_tb   (addr_r_s)
  );

  DW_ram_r_w_2c DUT (
    .clk      (clk_s),
    .rst_n    (rst_n_s),
    .en_w_n   (en_w_n_s),
    .addr_w   (addr_w_s),
    .data_w   (data_w_s),
    .en_r_n   (en_r_n_s),
    .addr_r   (addr_r_s),
    .data_r_a (data_r_a_s),
    .data_r   (data_r_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("mem.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("mem.vcd");
    $dumpvars;
`endif
    #1000000 $display("TEST FAILED: timeout");
    $finish;
  end
endmodule : mem_test_top
