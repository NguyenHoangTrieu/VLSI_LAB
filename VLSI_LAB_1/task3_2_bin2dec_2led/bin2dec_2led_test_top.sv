module bin2dec_2led_test_top;

  logic [3:0] v_s;
  logic [6:0] d1_m1_s, d0_m1_s, d1_m2_s, d0_m2_s;

  test test_01 (
    .d1_led_m1_tb (d1_m1_s),
    .d0_led_m1_tb (d0_m1_s),
    .d1_led_m2_tb (d1_m2_s),
    .d0_led_m2_tb (d0_m2_s),
    .v_tb         (v_s)
  );

  bin2dec_2led_m1 dut_m1 (.v(v_s), .d1_led(d1_m1_s), .d0_led(d0_m1_s));
  bin2dec_2led_m2 dut_m2 (.v(v_s), .d1_led(d1_m2_s), .d0_led(d0_m2_s));

  initial begin
`ifdef VCS
    $fsdbDumpfile("bin2dec_2led.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("bin2dec_2led.vcd");
    $dumpvars;
`endif
    #500 $finish;
  end

endmodule : bin2dec_2led_test_top
