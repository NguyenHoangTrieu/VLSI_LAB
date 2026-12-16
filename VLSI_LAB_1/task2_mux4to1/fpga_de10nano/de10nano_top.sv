// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for task2_mux4to1
// SW up = 1, KEY pressed = 0 (push-buttons are debounced), LED 1 = on.
// SW[3:0]=d3..d0, select s = {KEY[1],KEY[0]} inverted (pressed = 1). LED[0]=mux4to1 (case), LED[1]=mux4to1_idx.
module de10nano_top (
  input logic [3:0] SW,
  input logic [1:0] KEY,
  output logic [7:0] LED
);

  logic       m, m_idx;
  logic [1:0] s;
  assign s = ~KEY;
  mux4to1     u_mux     (.d0(SW[0]), .d1(SW[1]), .d2(SW[2]), .d3(SW[3]), .s(s), .m(m));
  mux4to1_idx u_mux_idx (.d0(SW[0]), .d1(SW[1]), .d2(SW[2]), .d3(SW[3]), .s(s), .m(m_idx));
  assign LED = {6'b000000, m_idx, m};

endmodule : de10nano_top
