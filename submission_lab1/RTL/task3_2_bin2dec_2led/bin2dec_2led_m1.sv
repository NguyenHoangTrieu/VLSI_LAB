module bin2dec_2led_m1 (
  input  logic [3:0] v,
  output logic [6:0] d1_led,
  output logic [6:0] d0_led
);
  logic       z;
  logic [3:0] a, d0;

  comparator_gt9 u_cmp (.v(v), .z(z));
  circuit_a      u_a   (.v(v), .a(a));

  assign d0 = (z == 1'b1) ? a : v;

  hex2led7 u_hex_d1 (.hex_in({3'b000, z}), .led_7_out(d1_led));
  hex2led7 u_hex_d0 (.hex_in(d0),          .led_7_out(d0_led));
endmodule : bin2dec_2led_m1
