// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for task3_1_hex2led7
// SW up = 1, KEY pressed = 0 (push-buttons are debounced), LED 1 = on.
// SW[3:0]=hex digit. Segments {g..a} on LED[6:0] and on GPIO_0[6:0] (for an external common-cathode 7-seg; the board has none).
module de10nano_top (
  input logic [3:0] SW,
  output logic [7:0] LED,
  output logic [6:0] GPIO_0
);

  logic [6:0] seg;
  hex2led7 u_hex2led7 (.hex_in(SW), .led_7_out(seg));
  assign LED    = {1'b0, seg};
  assign GPIO_0 = seg;

endmodule : de10nano_top
