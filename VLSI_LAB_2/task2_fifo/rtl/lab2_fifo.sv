// Lab2 - Task 2: synchronous FIFO, 8 entries x 8 bits = FIFO controller + memory of Task 1.
// data_r is valid in the cycle where data_r_a = 1 (one clock after an accepted read).
`include "global_def.sv"

module lab2_fifo (
  input  logic              clk,
  input  logic              rst_n,
  input  logic              req_w_n,
  input  logic [`width-1:0] data_w,
  input  logic              req_r_n,
  output logic [`width-1:0] data_r,
  output logic              data_r_a,
  output logic              fifo_full,
  output logic              fifo_empty
);
  logic                   en_w_n, en_r_n;
  logic [`addr_width-1:0] ptr_w, ptr_r;

  fifo_ctrl u_ctrl (
    .clk        (clk),
    .rst_n      (rst_n),
    .req_w_n    (req_w_n),
    .req_r_n    (req_r_n),
    .en_w_n     (en_w_n),
    .en_r_n     (en_r_n),
    .ptr_w      (ptr_w),
    .ptr_r      (ptr_r),
    .fifo_full  (fifo_full),
    .fifo_empty (fifo_empty)
  );

  DW_ram_r_w_2c u_mem (
    .clk      (clk),
    .rst_n    (rst_n),
    .en_w_n   (en_w_n),
    .addr_w   (ptr_w),
    .data_w   (data_w),
    .en_r_n   (en_r_n),
    .addr_r   (ptr_r),
    .data_r_a (data_r_a),
    .data_r   (data_r)
  );

endmodule : lab2_fifo
