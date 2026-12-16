// DE10-Nano (Cyclone V SoC 5CSEBA6U23I7) wrapper for task3_2_bin2dec_2led
// SW up = 1, KEY pressed = 0 (push-buttons are debounced), LED 1 = on.
// SW[3:0]=v (0..15). Ones digit on GPIO_0[6:0] (and LED[6:0]), tens digit on GPIO_0[13:7] (external 2x 7-seg).
module de10nano_top (
  input logic [3:0] SW,
  output logic [7:0] LED,
  output logic [13:0] GPIO_0
);

  logic [6:0] d1_led, d0_led;
  bin2dec_2led_m1 u_bin2dec (.v(SW), .d1_led(d1_led), .d0_led(d0_led));
  assign LED    = {1'b0, d0_led};
  assign GPIO_0 = {d1_led, d0_led};

endmodule : de10nano_top
