module hex2led7_test_top;

  logic [3:0] hex_in_s;
  logic [6:0] led_7_out_s;

  test test_01 (
    .led_7_out_tb (led_7_out_s),
    .hex_in_tb    (hex_in_s)
  );

  hex2led7 hex2led7_00 (
    .hex_in    (hex_in_s),
    .led_7_out (led_7_out_s)
  );

  initial begin
`ifdef VCS
    $fsdbDumpfile("hex2led7.fsdb");
    $fsdbDumpvars;
`else
    $dumpfile("hex2led7.vcd");
    $dumpvars;
`endif
    #500 $finish;
  end

endmodule : hex2led7_test_top
