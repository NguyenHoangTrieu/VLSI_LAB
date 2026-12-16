// Test program for Task 3-2: v = 0..15 -> two decimal digits on two 7-seg LEDs
program automatic test (
  input  logic [6:0] d1_led_m1_tb,
  input  logic [6:0] d0_led_m1_tb,
  input  logic [6:0] d1_led_m2_tb,
  input  logic [6:0] d0_led_m2_tb,
  output logic [3:0] v_tb
);
  int errors;
  logic [6:0] seg [10];   // expected patterns for digits 0..9
  logic [6:0] exp_d1, exp_d0;

  initial begin
    seg[0] = 7'h3F; seg[1] = 7'h06; seg[2] = 7'h5B; seg[3] = 7'h4F; seg[4] = 7'h66;
    seg[5] = 7'h6D; seg[6] = 7'h7D; seg[7] = 7'h07; seg[8] = 7'h7F; seg[9] = 7'h6F;
  end

  initial begin
    errors = 0;
    #1;
    for (integer i = 0; i < 16; i = i + 1) begin
      v_tb   = i[3:0];
      #5;
      exp_d1 = seg[i / 10];
      exp_d0 = seg[i % 10];
      $display("v=%2d -> M1: d1=%b d0=%b | M2: d1=%b d0=%b | expected d1=%b d0=%b",
               i, d1_led_m1_tb, d0_led_m1_tb, d1_led_m2_tb, d0_led_m2_tb, exp_d1, exp_d0);
      if (d1_led_m1_tb !== exp_d1 || d0_led_m1_tb !== exp_d0 ||
          d1_led_m2_tb !== exp_d1 || d0_led_m2_tb !== exp_d0) begin
        errors++;
        $display("  ERROR at v=%0d", i);
      end
      #5;
    end
    if (errors == 0) $display("TEST PASSED: bin2dec_2led (16 vectors, both methods)");
    else             $display("TEST FAILED: bin2dec_2led, %0d error(s)", errors);
  end
endprogram : test
