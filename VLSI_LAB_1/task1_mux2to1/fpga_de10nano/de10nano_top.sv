// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for task1_mux2to1
// SW up = 1, KEY pressed = 0 (push-buttons are debounced), LED 1 = on.
// SW[0]=x, SW[1]=y, SW[2]=s. LED[0]=mux2to1 (assign), LED[1]=mux2to1_comb (always_comb).
module de10nano_top (
  input logic [2:0] SW,
  output logic [7:0] LED
);

  logic m, m_comb;
  mux2to1      u_mux      (.x(SW[0]), .y(SW[1]), .s(SW[2]), .m(m));
  mux2to1_comb u_mux_comb (.x(SW[0]), .y(SW[1]), .s(SW[2]), .m(m_comb));
  assign LED = {6'b000000, m_comb, m};

endmodule : de10nano_top
