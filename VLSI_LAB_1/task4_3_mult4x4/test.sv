// Test program for Task 4-3: exhaustive test of the 4x4 multiplier (256 vectors), both methods
program automatic test (
  input  logic [7:0] p_fa_tb,
  input  logic [7:0] p_addn_tb,
  output logic [3:0] a_tb,
  output logic [3:0] b_tb
);
  int errors;
  logic [7:0] exp_p;

  initial begin
    errors = 0;
    #1;
    for (integer i = 0; i < 256; i = i + 1) begin
      {b_tb, a_tb} = i[7:0];
      #5;
      exp_p = 8'(a_tb) * 8'(b_tb);
      if (p_fa_tb !== exp_p || p_addn_tb !== exp_p) begin
        errors++;
        $display("ERROR: %0d x %0d -> FA=%0d ADDN=%0d expected %0d", a_tb, b_tb, p_fa_tb, p_addn_tb, exp_p);
      end
      #5;
    end
    if (errors == 0) $display("TEST PASSED: mult4x4 (256 vectors, both methods)");
    else             $display("TEST FAILED: mult4x4, %0d error(s)", errors);
  end
endprogram : test
