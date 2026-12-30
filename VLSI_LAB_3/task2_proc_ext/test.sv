// Test program for Task 2: steps through the program in inst_mem and compares every instruction
// word, its number of clocks and all registers with a hand-calculated table.
program automatic test (
  input  logic             pclock,
  input  logic             done_tb,
  input  logic [4:0]       addr_tb,
  input  logic [15:0]      din_tb,
  input  logic [15:0]      buswires_tb,
  input  logic [7:0][15:0] regs_tb,
  output logic             mclock_tb,
  output logic             resetn_tb,
  output logic             run_tb
);
  int errors, n_instr;
  logic [7:0][15:0] model;
  logic [15:0] exp_instr [32];
  logic [15:0] exp_value [32];        // rX after the instruction

  task automatic fail(input string msg);
    errors++;
    if (errors <= 20) $display("ERROR t=%0t: %s", $time, msg);
  endtask

  task automatic reset();
    resetn_tb = 1'b0; run_tb = 1'b0; mclock_tb = 1'b0;
    model = '0;
    repeat (3) @(negedge pclock);
    if (addr_tb !== 5'd0 || regs_tb !== '0 || done_tb !== 1'b0) fail("wrong reset values");
    resetn_tb = 1'b1;
    @(negedge pclock);
  endtask

  // fetch: one mclock pulse while pclock is low, so din is stable at the pclock edge
  task automatic fetch();
    #1 mclock_tb = 1'b1;
    #2 mclock_tb = 1'b0;
    #1;
  endtask

  task automatic step(input int i);
    int clocks, exp_clocks;
    logic [2:0] x;
    fetch();
    x = exp_instr[i][11:9];
    if (din_tb !== exp_instr[i])  fail($sformatf("address %0d: din=%h, expected %h", i, din_tb, exp_instr[i]));
    if (addr_tb !== 5'(i + 1))    fail($sformatf("address %0d: counter=%0d", i, addr_tb));
    exp_clocks = exp_instr[i][14] ? 4 : 2;
    clocks = 1;                                 // T0
    run_tb = 1'b1;
    do begin @(negedge pclock); clocks++; end while (done_tb !== 1'b1 && clocks < 10);
    run_tb = 1'b0;
    if (clocks != exp_clocks)          fail($sformatf("address %0d: %0d clocks, expected %0d", i, clocks, exp_clocks));
    if (buswires_tb !== exp_value[i])  fail($sformatf("address %0d: bus=%h, expected %h", i, buswires_tb, exp_value[i]));
    @(negedge pclock);
    model[x] = exp_value[i];
    if (regs_tb !== model) fail($sformatf("address %0d: regs=%h, expected %h", i, regs_tb, model));
    if (n_instr < 16)
      $display("  addr %2d: %h  r%0d = %h  (%0d clocks)", i, din_tb, x, regs_tb[x], clocks);
    n_instr++;
  endtask

  initial begin
    errors = 0; n_instr = 0;
    foreach (exp_instr[i]) begin exp_instr[i] = 16'h0000; exp_value[i] = 16'h0002; end
    exp_instr[0]  = 16'h1005; exp_value[0]  = 16'h0005;
    exp_instr[1]  = 16'h13fd; exp_value[1]  = 16'hfffd;
    exp_instr[2]  = 16'h4001; exp_value[2]  = 16'h0002;
    exp_instr[3]  = 16'h3412; exp_value[3]  = 16'h1200;
    exp_instr[4]  = 16'h5434; exp_value[4]  = 16'h1234;
    exp_instr[5]  = 16'h0602; exp_value[5]  = 16'h1234;
    exp_instr[6]  = 16'h6600; exp_value[6]  = 16'h1232;
    exp_instr[7]  = 16'h7632; exp_value[7]  = 16'h1200;
    exp_instr[8]  = 16'h18ff; exp_value[8]  = 16'h00ff;
    exp_instr[9]  = 16'h5801; exp_value[9]  = 16'h0100;
    exp_instr[10] = 16'h3a80; exp_value[10] = 16'h8000;
    exp_instr[11] = 16'h7a01; exp_value[11] = 16'h7fff;
    exp_instr[12] = 16'h0c05; exp_value[12] = 16'h7fff;
    exp_instr[13] = 16'h4c06; exp_value[13] = 16'hfffe;
    exp_instr[14] = 16'h1fff; exp_value[14] = 16'hffff;
    exp_instr[15] = 16'h6e07; exp_value[15] = 16'h0000;

    reset();
    for (int i = 0; i < 80; i++) begin          // 2.5 rounds: the counter wraps 31 -> 0
      step(i % 32);
      if (i % 5 == 4) repeat (3) @(negedge pclock);
    end
    // run = 0: fetching goes on, but nothing is executed
    repeat (4) begin fetch(); repeat (4) @(negedge pclock); end
    if (regs_tb !== model || done_tb !== 1'b0) fail("executed with run = 0");
    // after a reset the program starts again at address 0
    reset();
    for (int i = 0; i < 16; i++) step(i);

    if (errors == 0) $display("TEST PASSED: proc_ext, %0d instructions checked", n_instr);
    else             $display("TEST FAILED: proc_ext, %0d error(s)", errors);
    $finish;
  end
endprogram : test
