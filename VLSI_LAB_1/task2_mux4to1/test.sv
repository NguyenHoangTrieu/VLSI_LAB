// Test program for Task 2: all 64 combinations of {d3..d0, s}
program automatic test (
  input  logic       m_tb,
  input  logic       m_idx_tb,
  output logic       d0_tb,
  output logic       d1_tb,
  output logic       d2_tb,
  output logic       d3_tb,
  output logic [1:0] s_tb
);
  int errors;
  logic       exp_m;
  logic [3:0] dv;

  initial begin
    errors = 0;
    for (integer i = 0; i < 64; i = i + 1) begin
      {d3_tb, d2_tb, d1_tb, d0_tb, s_tb} = i[5:0];
      #5;
      dv    = {d3_tb, d2_tb, d1_tb, d0_tb};
      exp_m = dv[s_tb];
      if (m_tb !== exp_m || m_idx_tb !== exp_m) begin
        errors++;
        $display("ERROR: d=%b s=%b -> m=%b m_idx=%b (expected %b)", dv, s_tb, m_tb, m_idx_tb, exp_m);
      end
      #5;
    end
    if (errors == 0) $display("TEST PASSED: mux4to1 (64 vectors)");
    else             $display("TEST FAILED: mux4to1, %0d error(s)", errors);
  end
endprogram : test
