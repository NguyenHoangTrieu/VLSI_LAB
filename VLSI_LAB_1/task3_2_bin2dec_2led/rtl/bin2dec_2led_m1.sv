// Lab1 - Task 3-2 (Method 1): circuit from the block diagram
//   comparator(v>9) -> d1 digit (0/1); mux(z ? circuit_a : v) -> d0 digit
module bin2dec_2led_m1 (
  input  logic [3:0] v,
  output logic [6:0] d1_led,   // tens digit (0 or 1)
  output logic [6:0] d0_led    // ones digit
);
  logic       z;
  logic [3:0] a, d0;

  comparator_gt9 u_cmp (.v(v), .z(z));
  circuit_a      u_a   (.v(v), .a(a));

  assign d0 = (z == 1'b1) ? a : v;   // 4-bit 2-to-1 mux

  hex2led7 u_hex_d1 (.hex_in({3'b000, z}), .led_7_out(d1_led));
  hex2led7 u_hex_d0 (.hex_in(d0),          .led_7_out(d0_led));
endmodule : bin2dec_2led_m1
