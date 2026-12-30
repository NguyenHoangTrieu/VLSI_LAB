// Lab3 - simple 16-bit processor: mv, mvt, add, sub (guide pages 51-54).
// din is captured in T0 while run = 1. done = 1 in the last cycle of each instruction; rX holds
// the result after the clock edge that ends that cycle.
// buswires is an extra output (not in the guide's top_io). Without it no result leaves the chip,
// and synthesis would remove all the registers.
module simple_proc (
  input  logic        clk,
  input  logic        rst_n,
  input  logic [15:0] din,
  input  logic        run,
  output logic        done,
  output logic [15:0] buswires
);
  logic [3:0]  op;
  logic [2:0]  rx, ry;
  logic        ir_in, a_in, g_in, add_sub;
  logic [7:0]  r_in;
  logic [3:0]  select;

  proc_ctrl u_ctrl (
    .clk     (clk),
    .rst_n   (rst_n),
    .run     (run),
    .op      (op),
    .rx      (rx),
    .ry      (ry),
    .ir_in   (ir_in),
    .r_in    (r_in),
    .a_in    (a_in),
    .g_in    (g_in),
    .add_sub (add_sub),
    .select  (select),
    .done    (done)
  );

  proc_datapath u_dp (
    .clk      (clk),
    .rst_n    (rst_n),
    .din      (din),
    .ir_in    (ir_in),
    .r_in     (r_in),
    .a_in     (a_in),
    .g_in     (g_in),
    .add_sub  (add_sub),
    .select   (select),
    .op       (op),
    .rx       (rx),
    .ry       (ry),
    .buswires (buswires)
  );

endmodule : simple_proc
