// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for task7_fsm_seq
// SW up = 1, KEY pressed = 0 (push-buttons are debounced), LED 1 = on.
// w=SW[0], KEY[0]=reset, ~1.5 Hz clock. LED[0]=z, LED[1]=slow clock, LED[2]=w.
module de10nano_top (
  input logic FPGA_CLK1_50,
  input logic [0:0] SW,
  input logic [0:0] KEY,
  output logic [7:0] LED
);

  logic clk_s, z;
  clk_slow u_clk_slow (.clk_in(FPGA_CLK1_50), .rst_n(KEY[0]), .clk_out(clk_s));
  fsm_seq  u_fsm      (.clk(clk_s), .rst_n(KEY[0]), .w(SW[0]), .z(z));
  assign LED = {5'b00000, SW[0], clk_s, z};

endmodule : de10nano_top
