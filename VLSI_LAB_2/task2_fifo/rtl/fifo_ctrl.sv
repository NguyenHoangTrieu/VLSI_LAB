// Lab2 - Task 2: controller of the synchronous FIFO (pointers, counters, flags).
// A write request while full and a read request while empty are ignored.
`include "global_def.sv"

module fifo_ctrl (
  input  logic                   clk,
  input  logic                   rst_n,
  input  logic                   req_w_n,     // active-low write request
  input  logic                   req_r_n,     // active-low read request
  output logic                   en_w_n,      // accepted write -> memory
  output logic                   en_r_n,      // accepted read  -> memory
  output logic [`addr_width-1:0] ptr_w,
  output logic [`addr_width-1:0] ptr_r,
  output logic                   fifo_full,
  output logic                   fifo_empty
);
  // counters need addr_width+1 bits to hold 0..depth
  localparam logic [`addr_width:0]   CNT_ONE  = {{`addr_width{1'b0}}, 1'b1};
  localparam logic [`addr_width:0]   CNT_FULL = {1'b1, {`addr_width{1'b0}}};   // depth = 2^addr_width
  localparam logic [`addr_width-1:0] PTR_ONE  = {{(`addr_width-1){1'b0}}, 1'b1};

  logic                 push, pop;
  logic                 push_q;       // push delayed by one clock
  logic [`addr_width:0] entry_cnt;    // entries in use         -> full
  logic [`addr_width:0] ready_cnt;    // entries that can be read -> empty

  assign push   = (req_w_n == 1'b0) && (fifo_full == 1'b0);
  assign pop    = (req_r_n == 1'b0) && (fifo_empty == 1'b0);
  assign en_w_n = ~push;
  assign en_r_n = ~pop;

  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) begin
      ptr_w <= '0;
      ptr_r <= '0;
    end else begin
      if (push) ptr_w <= ptr_w + PTR_ONE;      // wraps 7 -> 0
      if (pop)  ptr_r <= ptr_r + PTR_ONE;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0)     entry_cnt <= '0;
    else if (push && !pop) entry_cnt <= entry_cnt + CNT_ONE;
    else if (pop && !push) entry_cnt <= entry_cnt - CNT_ONE;
  end

  // With mem_mode 5 the memory registers its write inputs, so a word reaches the array one
  // clock after the push. It is counted as readable only then; otherwise a read right after
  // the first write would return the old content.
  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) begin
      push_q    <= 1'b0;
      ready_cnt <= '0;
    end else begin
      push_q <= push;
      if (push_q && !pop)      ready_cnt <= ready_cnt + CNT_ONE;
      else if (pop && !push_q) ready_cnt <= ready_cnt - CNT_ONE;
    end
  end

  assign fifo_full  = (entry_cnt == CNT_FULL);
  assign fifo_empty = (ready_cnt == '0);

endmodule : fifo_ctrl
