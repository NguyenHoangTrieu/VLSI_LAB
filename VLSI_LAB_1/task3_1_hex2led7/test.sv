// Test program for Task 3-1: all 16 hex digits against an independent expected table
program automatic test (
  input  logic [6:0] led_7_out_tb,
  output logic [3:0] hex_in_tb
);
  int errors;
  // expected patterns (standard 7-seg, gfedcba), written independently of the RTL
  logic [6:0] exp_tab [16];
  initial begin
    exp_tab[0]  = 7'h3F; exp_tab[1]  = 7'h06; exp_tab[2]  = 7'h5B; exp_tab[3]  = 7'h4F;
    exp_tab[4]  = 7'h66; exp_tab[5]  = 7'h6D; exp_tab[6]  = 7'h7D; exp_tab[7]  = 7'h07;
    exp_tab[8]  = 7'h7F; exp_tab[9]  = 7'h6F; exp_tab[10] = 7'h77; exp_tab[11] = 7'h7C;
    exp_tab[12] = 7'h39; exp_tab[13] = 7'h5E; exp_tab[14] = 7'h79; exp_tab[15] = 7'h71;
  end

  initial begin
    errors = 0;
    #1;
    for (integer i = 0; i < 16; i = i + 1) begin
      hex_in_tb = i[3:0];
      #5;
      $display("hex_in=%h -> led_7_out=%b (expected %b)", hex_in_tb, led_7_out_tb, exp_tab[i]);
      if (led_7_out_tb !== exp_tab[i]) begin
        errors++;
        $display("  ERROR at hex_in=%h", hex_in_tb);
      end
      #5;
    end
    if (errors == 0) $display("TEST PASSED: hex2led7 (16 vectors)");
    else             $display("TEST FAILED: hex2led7, %0d error(s)", errors);
  end
endprogram : test
