// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for task6_accum8
// SW up = 1, KEY pressed = 0 (push-buttons are debounced), LED 1 = on.
// a={SW,SW}, KEY[0]=reset, ~1.5 Hz clock. LED[7:0]=S, GPIO_0[0]=carry, GPIO_0[1]=overflow (LEDs are all used by S).
module de10nano_top (
  input logic FPGA_CLK1_50,
  input logic [3:0] SW,
  input logic [0:0] KEY,
  output logic [7:0] LED,
  output logic [1:0] GPIO_0
);

  logic       clk_s, carry, overflow;
  logic [7:0] s;
  clk_slow u_clk_slow (.clk_in(FPGA_CLK1_50), .rst_n(KEY[0]), .clk_out(clk_s));
  accum8   u_accum    (.clk(clk_s), .rst_n(KEY[0]), .a({SW, SW}), .s(s), .carry(carry), .overflow(overflow));
  assign LED    = s;
  assign GPIO_0 = {overflow, carry};

endmodule : de10nano_top
