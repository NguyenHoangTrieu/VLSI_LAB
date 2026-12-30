`include "global_def.sv"

program automatic test (
  input  logic              clk,
  input  logic [`width-1:0] data_r_tb,
  input  logic              data_r_a_tb,
  input  logic              fifo_full_tb,
  input  logic              fifo_empty_tb,
  output logic              rst_n_tb,
  output logic              req_w_n_tb,
  output logic [`width-1:0] data_w_tb,
  output logic              req_r_n_tb
);
  int errors, n_reads, n_full, n_over, n_under, n_both;
  int n_fresh;
  logic [`width-1:0] model_q [$];
  logic [`width-1:0] exp_q   [$];

  task automatic fail(input string msg);
    errors++;
    if (errors <= 20) $display("ERROR t=%0t: %s", $time, msg);
  endtask

  task automatic cycle(input logic wr, input logic rd, input logic [`width-1:0] data);
    logic do_push, do_pop;
    req_w_n_tb = ~wr; req_r_n_tb = ~rd; data_w_tb = data;
    do_push = wr && (model_q.size() < `depth);
    do_pop  = rd && !fifo_empty_tb;
    if (wr && !do_push)    n_over++;
    if (rd && !do_pop)     n_under++;
    if (do_push && do_pop) n_both++;
    @(negedge clk);
    if (do_pop) begin
      if (model_q.size() == 0) fail("read accepted although the FIFO is empty");
      else begin exp_q.push_back(model_q[0]); void'(model_q.pop_front()); end
    end
    if (do_push) model_q.push_back(data);
    n_fresh = do_push ? 1 : 0;
    check();
  endtask

  task automatic check();
    if (data_r_a_tb === 1'b1) begin
      if (exp_q.size() == 0) fail("data_r_a without an accepted read");
      else begin
        n_reads++;
        if (data_r_tb !== exp_q[0])
          fail($sformatf("expected_data=%h != data_r=%h", exp_q[0], data_r_tb));
        void'(exp_q.pop_front());
      end
    end
    if (exp_q.size() > 2) fail("read data missing");
    if (fifo_full_tb !== (model_q.size() == `depth))
      fail($sformatf("fifo_full=%b with %0d entries", fifo_full_tb, model_q.size()));
    if (fifo_full_tb === 1'b1) n_full++;
    if (model_q.size() == 0 && fifo_empty_tb !== 1'b1) fail("fifo_empty=0 with 0 entries");
    if (model_q.size() > n_fresh && fifo_empty_tb !== 1'b0)
      fail($sformatf("fifo_empty=1 with %0d entries", model_q.size()));
  endtask

  task automatic reset();
    rst_n_tb = 1'b0;
    req_w_n_tb = 1'b1; req_r_n_tb = 1'b1; data_w_tb = '0;
    model_q.delete(); exp_q.delete(); n_fresh = 0;
    repeat (3) @(negedge clk);
    if (fifo_empty_tb !== 1'b1 || fifo_full_tb !== 1'b0) fail("wrong flags in reset");
    rst_n_tb = 1'b1;
    @(negedge clk);
  endtask

  task automatic fifo_write(input logic [`width-1:0] data); cycle(1'b1, 1'b0, data); endtask
  task automatic fifo_read();                               cycle(1'b0, 1'b1, '0);   endtask
  task automatic idle(input int n); repeat (n) cycle(1'b0, 1'b0, '0); endtask

  task automatic traffic(input int n, input int pw, input int pr);
    repeat (n) cycle($urandom_range(99) < pw, $urandom_range(99) < pr, `width'($urandom));
  endtask

  initial begin
    errors = 0; n_reads = 0; n_full = 0; n_over = 0; n_under = 0; n_both = 0;
    reset();

    for (int i = 0; i < 8; i++) fifo_write(`width'(8'ha0 + i));
    if (fifo_full_tb !== 1'b1) fail("not full after 8 writes");
    fifo_write(8'hee); fifo_write(8'hef);
    idle(5);
    for (int i = 0; i < 8; i++) fifo_read();
    if (fifo_empty_tb !== 1'b1) fail("not empty after 8 reads");
    fifo_read(); fifo_read(); idle(3);
    for (int i = 0; i < 20; i++) begin
      cycle(1'b1, 1'b1, `width'(8'h10 + i));
      repeat (4) fifo_read();
    end
    for (int i = 0; i < 4; i++) fifo_write(`width'(8'h50 + i));
    idle(2);
    for (int i = 0; i < 30; i++) cycle(1'b1, 1'b1, `width'(8'h60 + i));
    traffic(500, 80, 30);
    traffic(500, 30, 80);
    traffic(1000, 50, 50);
    traffic(200, 100, 100);
    reset();
    traffic(200, 60, 60);
    repeat (12) fifo_read();
    idle(4);
    if (exp_q.size() != 0 || model_q.size() != 0) fail("data left in the FIFO after drain");

    if (n_full == 0 || n_over == 0 || n_under == 0 || n_both == 0) fail("stimulus missed a case");
    if (errors == 0)
      $display("TEST PASSED: lab2_fifo, %0d reads checked (full %0d clocks, %0d writes while full, %0d reads while empty, %0d read+write)",
               n_reads, n_full, n_over, n_under, n_both);
    else $display("TEST FAILED: lab2_fifo, %0d error(s)", errors);
    $finish;
  end
endprogram : test
