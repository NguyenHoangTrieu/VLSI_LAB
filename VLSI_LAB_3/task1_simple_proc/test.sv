// Test program for Task 1. A model of r0..r7 is compared with the DUT in every clock, together
// with done (cycle count) and the result on the bus. Stimulus changes on the falling edge.
program automatic test (
  input  logic             clk,
  input  logic             done_tb,
  input  logic [15:0]      buswires_tb,
  input  logic [7:0][15:0] regs_tb,
  output logic             rst_n_tb,
  output logic             run_tb,
  output logic [15:0]      din_tb
);
  int errors, n_instr, n_undef, n_idle;
  int n_op [16];                      // executed instructions per ir[15:12]
  logic [7:0][15:0] model;

  task automatic fail(input string msg);
    errors++;
    if (errors <= 20) $display("ERROR t=%0t: %s", $time, msg);
  endtask

  task automatic check(input logic exp_done, input string where);
    if (done_tb !== exp_done) fail($sformatf("%s: done=%b, expected %b", where, done_tb, exp_done));
    if (regs_tb !== model)    fail($sformatf("%s: regs=%h, expected %h", where, regs_tb, model));
  endtask

  task automatic reset();
    rst_n_tb = 1'b0; run_tb = 1'b0; din_tb = '0;
    model = '0;
    repeat (3) @(negedge clk);
    check(1'b0, "reset");
    rst_n_tb = 1'b1;
    @(negedge clk);
  endtask

  // run = 0: nothing may happen, whatever is on din
  task automatic idle(input int n);
    repeat (n) begin
      run_tb = 1'b0; din_tb = 16'($urandom);
      @(negedge clk);
      n_idle++;
      check(1'b0, "idle");
    end
  endtask

  // expected behaviour of one instruction, written from the instruction table
  function automatic void predict(input logic [15:0] instr, output logic wr,
                                  output logic [15:0] res, output int last);
    int x, op2;
    x   = int'(model[instr[11:9]]);
    op2 = int'(model[instr[2:0]]);
    if (instr[12]) begin
      op2 = int'(instr[8:0]);
      if (op2 > 255) op2 = op2 - 512;
    end
    wr = 1'b1; res = '0; last = 1;
    case (instr[15:12])
      4'b0000, 4'b0001: res = 16'(op2);
      4'b0011:          res = 16'(int'(instr[7:0]) * 256);
      4'b0100, 4'b0101: begin res = 16'(x + op2); last = 3; end
      4'b0110, 4'b0111: begin res = 16'(x - op2); last = 3; end
      default:          wr = 1'b0;
    endcase
  endfunction

  // Called in T0, returns in the next T0.
  task automatic exec(input logic [15:0] instr);
    logic wr;
    logic [15:0] res;
    int last;
    predict(instr, wr, res, last);
    run_tb = 1'b1; din_tb = instr;
    #1 check(1'b0, "T0");
    for (int t = 1; t <= last; t++) begin
      @(negedge clk);
      check(t == last, $sformatf("T%0d of %h", t, instr));
      if (t == last && wr && buswires_tb !== res)
        fail($sformatf("%h: bus=%h, expected %h", instr, buswires_tb, res));
      run_tb = 1'($urandom); din_tb = 16'($urandom);     // must be ignored outside T0
    end
    if (wr) model[instr[11:9]] = res;
    else    n_undef++;
    @(negedge clk);
    run_tb = 1'b0;
    #1 check(1'b0, $sformatf("after %h", instr));
    n_instr++;
    n_op[instr[15:12]]++;
  endtask

  // directed instruction with the expected value from hand calculation
  task automatic show(input string name, input logic [15:0] instr, input logic [15:0] value);
    exec(instr);
    $display("  %s %b   r%0d = %h", name, instr, instr[11:9], regs_tb[instr[11:9]]);
    if (regs_tb[instr[11:9]] !== value) fail($sformatf("%s: expected %h", name, value));
  endtask

  initial begin
    errors = 0; n_instr = 0; n_undef = 0; n_idle = 0;
    foreach (n_op[i]) n_op[i] = 0;
    reset();

    // 1) every instruction form
    show("mv  r0,#5   ", 16'b0001_000_000000101, 16'h0005);
    show("mv  r1,#-3  ", 16'b0001_001_111111101, 16'hfffd);
    show("mv  r2,r0   ", 16'b0000_010_000000_000, 16'h0005);
    show("mvt r3,#12h ", 16'b0011_011_000010010, 16'h1200);
    show("add r3,#34h ", 16'b0101_011_000110100, 16'h1234);
    show("add r2,r1   ", 16'b0100_010_000000_001, 16'h0002);
    show("sub r3,r2   ", 16'b0110_011_000000_010, 16'h1232);
    show("sub r3,#32h ", 16'b0111_011_000110010, 16'h1200);
    // 2) corner cases: same register, overflow, borrow, negative immediate
    show("mvt r4,#80h ", 16'b0011_100_010000000, 16'h8000);
    show("sub r4,#1   ", 16'b0111_100_000000001, 16'h7fff);
    show("add r4,r4   ", 16'b0100_100_000000_100, 16'hfffe);
    show("add r4,#2   ", 16'b0101_100_000000010, 16'h0000);
    show("sub r4,#1   ", 16'b0111_100_000000001, 16'hffff);
    show("sub r4,r4   ", 16'b0110_100_000000_100, 16'h0000);
    show("add r4,#-1  ", 16'b0101_100_111111111, 16'hffff);
    show("mv  r5,#-256", 16'b0001_101_100000000, 16'hff00);
    idle(5);
    // 3) reset in the middle of an add
    run_tb = 1'b1; din_tb = 16'b0101_000_000000001;
    repeat (2) @(negedge clk);
    reset();
    // 4) every opcode (also undefined ones) with every rX / rY pair
    for (int op = 0; op < 16; op++)
      for (int x = 0; x < 8; x++)
        for (int y = 0; y < 8; y++) begin
          exec({4'b0011, 3'(y), 9'($urandom)});
          exec({4'b0101, 3'(y), 9'($urandom)});
          exec({4'(op), 3'(x), 6'($urandom), 3'(y)});
        end
    // 5) random instructions, back to back or with gaps
    repeat (5000) begin
      if ($urandom_range(3) == 0) idle($urandom_range(3));
      exec(16'($urandom));
    end

    foreach (n_op[i]) if (n_op[i] == 0) fail($sformatf("opcode %0d never executed", i));
    if (errors == 0)
      $display("TEST PASSED: simple_proc, %0d instructions checked (mv %0d, mvt %0d, add %0d, sub %0d, undefined %0d), %0d idle clocks",
               n_instr, n_op[0] + n_op[1], n_op[3], n_op[4] + n_op[5], n_op[6] + n_op[7], n_undef, n_idle);
    else $display("TEST FAILED: simple_proc, %0d error(s)", errors);
    $finish;
  end
endprogram : test
