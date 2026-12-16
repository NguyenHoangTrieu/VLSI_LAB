// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for task4_1_adder4
// SW up = 1, KEY pressed = 0 (push-buttons are debounced), LED 1 = on.
// a=SW[3:0], b=4'b0101 (constant, only 4 switches), cin = KEY[0] pressed. LED[3:0]=s, LED[4]=cout.
module de10nano_top (
  input logic [3:0] SW,
  input logic [0:0] KEY,
  output logic [7:0] LED
);

  logic [3:0] s;
  logic       cout;
  adder4_fa u_adder (.a(SW), .b(4'b0101), .cin(~KEY[0]), .s(s), .cout(cout));
  assign LED = {3'b000, cout, s};

endmodule : de10nano_top
