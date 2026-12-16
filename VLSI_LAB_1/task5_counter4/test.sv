// Test program for Task 5: counting, wrap-around (15 -> 0) and asynchronous reset
program automatic test (
  input  logic       clk,
  input  logic [3:0] count_tb,
  output logic       rst_n_tb
);
  int errors;
  logic [3:0] exp_cnt;

  task automatic check(input string what);
    if (count_tb !== exp_cnt) begin
      errors++;
      $display("ERROR (%s) t=%0t: count=%0d expected %0d", what, $time, count_tb, exp_cnt);
    end
  endtask

  initial begin
    errors   = 0;
    exp_cnt  = 4'd0;
    rst_n_tb = 1'b0;                 // reset asserted from time 0
    #12 check("reset value");        // clk has no edge here -> async reset works
    @(negedge clk) rst_n_tb = 1'b1;  // release reset away from the active edge

    // count 40 cycles (covers wrap-around at 15 -> 0 twice)
    for (int i = 0; i < 40; i++) begin
      @(posedge clk);
      exp_cnt = exp_cnt + 4'd1;
      #1 check("counting");
    end

    // asynchronous reset in the middle of a clock cycle
    #2 rst_n_tb = 1'b0;
    #1 exp_cnt  = 4'd0;
    check("async reset");
    repeat (2) begin
      @(posedge clk);
      #1 check("held in reset");
    end
    @(negedge clk) rst_n_tb = 1'b1;
    for (int i = 0; i < 20; i++) begin
      @(posedge clk);
      exp_cnt = exp_cnt + 4'd1;
      #1 check("counting after reset");
    end

    if (errors == 0) $display("TEST PASSED: counter4");
    else             $display("TEST FAILED: counter4, %0d error(s)", errors);
  end
endprogram : test
