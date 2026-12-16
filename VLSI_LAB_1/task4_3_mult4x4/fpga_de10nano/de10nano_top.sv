// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for task4_3_mult4x4
// SW up = 1, KEY pressed = 0 (push-buttons are debounced), LED 1 = on.
// a=SW[3:0], b={2'b00, ~KEY[1:0]} (0..3). LED[7:0]=p=a*b.
module de10nano_top (
  input logic [3:0] SW,
  input logic [1:0] KEY,
  output logic [7:0] LED
);

  logic [7:0] p;
  mult4x4_fa u_mult (.a(SW), .b({2'b00, ~KEY}), .p(p));
  assign LED = p;

endmodule : de10nano_top
