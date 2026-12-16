// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for task5_counter4
// SW up = 1, KEY pressed = 0 (push-buttons are debounced), LED 1 = on.
// KEY[0] = reset (pressed = reset). Counter runs at ~1.5 Hz (clk_slow). LED[3:0]=count, LED[7]=slow clock.
module de10nano_top (
  input logic FPGA_CLK1_50,
  input logic [0:0] KEY,
  output logic [7:0] LED
);

  logic       clk_s;
  logic [3:0] count;
  clk_slow  u_clk_slow (.clk_in(FPGA_CLK1_50), .rst_n(KEY[0]), .clk_out(clk_s));
  counter4  u_counter  (.clk(clk_s), .rst_n(KEY[0]), .count(count));
  assign LED = {clk_s, 3'b000, count};

endmodule : de10nano_top
