// Test program for Task 7: directed sequences + random stream, compared with a run-length model
program automatic test (
  input  logic clk,
  input  logic z_tb,
  output logic rst_n_tb,
  output logic w_tb
);
  int errors;
  int run;           // length of the current run of equal inputs
  logic last_w;
  int n_z;           // number of cycles where z was expected high

  task automatic step(input logic w_val);
    logic exp_z;
    w_tb = w_val;
    @(posedge clk);
    if (run == 0 || w_val !== last_w) run = 1; else run++;
    last_w = w_val;
    exp_z  = (run >= 4);
    if (exp_z) n_z++;
    #1;
    if (z_tb !== exp_z) begin
      errors++;
      $display("ERROR t=%0t: w=%b z=%b expected %b (run=%0d)", $time, w_val, z_tb, exp_z, run);
    end
  endtask

  task automatic send(input string bits);
    for (int i = 0; i < bits.len(); i++) step(bits[i] == "1");
  endtask

  task automatic do_reset();
    rst_n_tb = 1'b0;
    run = 0;
    #1;
    if (z_tb !== 1'b0) begin errors++; $display("ERROR: z not 0 in reset"); end
    @(negedge clk) rst_n_tb = 1'b1;
  endtask

  initial begin
    errors = 0; n_z = 0; run = 0; last_w = 1'b0; w_tb = 1'b0;
    rst_n_tb = 1'b0;
    #12 do_reset();

    send("00000");            // pattern 00000
    send("1");  send("0000"); // pattern 10000  (the leading 1 is the "1" of the pattern)
    send("11111");            // pattern 11111
    send("0");  send("1111"); // pattern 01111
    send("00010001000");      // runs of 3 zeros: z must stay 0
    send("11101110111");      // runs of 3 ones: z must stay 0
    send("0101010101");       // alternating: z must stay 0
    send("00000000");         // long run: z stays 1
    send("11111111");

    // reset in the middle of a run, then the same run must start counting from scratch
    send("000");
    #2 do_reset();
    send("0");  send("0");  send("0");  send("0");

    for (int i = 0; i < 1000; i++) step(1'($urandom));

    #2 do_reset();
    send("1111");

    if (n_z == 0) begin errors++; $display("ERROR: z never expected high"); end
    if (errors == 0) $display("TEST PASSED: fsm_seq (z expected high in %0d cycles)", n_z);
    else             $display("TEST FAILED: fsm_seq, %0d error(s)", errors);
  end
endprogram : test
