// Test program for Task 4-1: exhaustive test of the 4-bit adder (a, b, cin = 512 vectors)
// Both implementations (full-adder chain and '+' operator) are checked.
program automatic test (
  input  logic [3:0] s_fa_tb,
  input  logic       cout_fa_tb,
  input  logic [3:0] s_tb,
  input  logic       cout_tb,
  output logic [3:0] a_tb,
  output logic [3:0] b_tb,
  output logic       cin_tb
);
  int errors;
  logic [4:0] exp_sum;

  initial begin
    errors = 0;
    #1;
    for (integer i = 0; i < 512; i = i + 1) begin
      {cin_tb, b_tb, a_tb} = i[8:0];
      #5;
      exp_sum = {1'b0, a_tb} + {1'b0, b_tb} + {4'b0, cin_tb};
      if ({cout_fa_tb, s_fa_tb} !== exp_sum || {cout_tb, s_tb} !== exp_sum) begin
        errors++;
        $display("ERROR: a=%0d b=%0d cin=%b -> FA:{%b,%0d} PLUS:{%b,%0d} expected %0d",
                 a_tb, b_tb, cin_tb, cout_fa_tb, s_fa_tb, cout_tb, s_tb, exp_sum);
      end
      #5;
    end
    if (errors == 0) $display("TEST PASSED: adder4 (512 vectors, both methods)");
    else             $display("TEST FAILED: adder4, %0d error(s)", errors);
  end
endprogram : test
