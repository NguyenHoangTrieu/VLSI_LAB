// Test program for Task 6: directed (carry / overflow cases) + random vectors vs. a reference model
program automatic test (
  input  logic       clk,
  input  logic [7:0] s_tb,
  input  logic       carry_tb,
  input  logic       overflow_tb,
  output logic       rst_n_tb,
  output logic [7:0] a_tb
);
  int errors;
  int n_carry, n_ovf;
  logic [7:0] a_r_m, s_m;
  logic       carry_m, ovf_m;

  // one clock: drive a, wait for the edge, update the reference model, compare
  task automatic step(input logic [7:0] a_val);
    logic [8:0] sum;
    int         sv;
    a_tb = a_val;
    @(posedge clk);
    sum     = {1'b0, a_r_m} + {1'b0, s_m};
    sv      = int'($signed(a_r_m)) + int'($signed(s_m));
    carry_m = sum[8];
    ovf_m   = (sv > 127) || (sv < -128);       // signed overflow, computed independently
    s_m     = sum[7:0];
    a_r_m   = a_val;
    #1;
    if (carry_m) n_carry++;
    if (ovf_m)   n_ovf++;
    if (s_tb !== s_m || carry_tb !== carry_m || overflow_tb !== ovf_m) begin
      errors++;
      $display("ERROR t=%0t: s=%0d carry=%b ovf=%b | expected s=%0d carry=%b ovf=%b",
               $time, s_tb, carry_tb, overflow_tb, s_m, carry_m, ovf_m);
    end
  endtask

  task automatic do_reset();
    rst_n_tb = 1'b0;
    a_r_m = 8'd0; s_m = 8'd0; carry_m = 1'b0; ovf_m = 1'b0;
    #1;
    if (s_tb !== 8'd0 || carry_tb !== 1'b0 || overflow_tb !== 1'b0) begin
      errors++;
      $display("ERROR: outputs not cleared by async reset");
    end
    @(negedge clk) rst_n_tb = 1'b1;
  endtask

  initial begin
    errors = 0; n_carry = 0; n_ovf = 0;
    a_tb = 8'd0;
    #12 do_reset();

    // directed: small additions, then positive overflow (127 -> 128+), then carry
    step(8'd1);  step(8'd2);  step(8'd3);  step(8'd0);
    step(8'd100); step(8'd100); step(8'd0); step(8'd0);          // 100+100+... positive overflow
    step(8'd200); step(8'd200); step(8'd0);                      // unsigned carry
    // negative overflow: -100 + -100 = -200
    do_reset();
    step(8'h9C); step(8'h9C); step(8'h9C); step(8'd0); step(8'd0);
    // 0x80 + 0x80 -> carry and overflow together
    do_reset();
    step(8'h80); step(8'h80); step(8'h80); step(8'd0); step(8'd0);

    // random
    for (int i = 0; i < 300; i++) begin
      step(8'($urandom));
    end

    // asynchronous reset in the middle of operation
    #2 do_reset();
    for (int i = 0; i < 20; i++) step(8'($urandom));

    if (n_carry == 0 || n_ovf == 0) begin
      errors++;
      $display("ERROR: stimulus did not exercise carry (%0d) or overflow (%0d)", n_carry, n_ovf);
    end
    if (errors == 0) $display("TEST PASSED: accum8 (carry seen %0d times, overflow %0d times)", n_carry, n_ovf);
    else             $display("TEST FAILED: accum8, %0d error(s)", errors);
  end
endprogram : test
