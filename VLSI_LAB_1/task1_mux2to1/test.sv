// Test program for Task 1: drive all 8 input combinations and self-check both DUTs
program automatic test (
  input  logic m_tb,        // output of mux2to1 (assign)
  input  logic m_comb_tb,   // output of mux2to1_comb (always_comb)
  output logic x_tb,
  output logic y_tb,
  output logic s_tb
);
  int errors;
  logic exp_m;

  // Gen data
  initial begin
    errors = 0;
    for (integer i = 0; i < 8; i = i + 1) begin
      {x_tb, y_tb, s_tb} = i[2:0];
      #5;
      exp_m = s_tb ? y_tb : x_tb;
      $display("x=%b, y=%b, s=%b -> m=%b, m_comb=%b (expected %b)", x_tb, y_tb, s_tb, m_tb, m_comb_tb, exp_m);
      if (m_tb !== exp_m || m_comb_tb !== exp_m) begin
        errors++;
        $display("  ERROR at i=%0d", i);
      end
      #5;
    end
    if (errors == 0) $display("TEST PASSED: mux2to1");
    else             $display("TEST FAILED: mux2to1, %0d error(s)", errors);
  end
endprogram : test
