`include "global_def.sv"

module DW_ram_r_w_2c (
  input  logic                   clk,
  input  logic                   rst_n,
  input  logic                   en_w_n,
  input  logic [`addr_width-1:0] addr_w,
  input  logic [`width-1:0]      data_w,
  input  logic                   en_r_n,
  input  logic [`addr_width-1:0] addr_r,
  output logic                   data_r_a,
  output logic [`width-1:0]      data_r
);

  DW_ram_r_w_2c_dff #(`width, `depth, `addr_width, `mem_mode, `rst_mode) U1 (
    .clk_w    (clk),
    .rst_w_n  (rst_n),
    .init_w_n (rst_n),
    .en_w_n   (en_w_n),
    .addr_w   (addr_w),
    .data_w   (data_w),
    .clk_r    (clk),
    .rst_r_n  (rst_n),
    .init_r_n (rst_n),
    .en_r_n   (en_r_n),
    .addr_r   (addr_r),
    .data_r_a (data_r_a),
    .data_r   (data_r)
  );

endmodule : DW_ram_r_w_2c
