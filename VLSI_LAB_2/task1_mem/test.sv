// Test program for Task 1: guide sequence, test cases generated from the spreadsheet,
// then random simultaneous read/write compared with a reference array.
// Stimulus changes on the falling edge, so there is no race with the DUT's rising edge.
`include "global_def.sv"

program automatic test (
  input  logic                   clk,
  input  logic                   data_r_a_tb,
  input  logic [`width-1:0]      data_r_tb,
  output logic                   rst_n_tb,
  output logic                   en_w_n_tb,
  output logic [`addr_width-1:0] addr_w_tb,
  output logic [`width-1:0]      data_w_tb,
  output logic                   en_r_n_tb,
  output logic [`addr_width-1:0] addr_r_tb
);
  int errors, n_reads;

  task automatic reset();
    rst_n_tb  = 1'b0;
    en_w_n_tb = 1'b1; addr_w_tb = '0; data_w_tb = '0;
    en_r_n_tb = 1'b1; addr_r_tb = '0;
    repeat (3) @(negedge clk);
    rst_n_tb = 1'b1;
    @(negedge clk);
  endtask

  task automatic compare(input logic [`addr_width-1:0] addr, input logic [`width-1:0] data);
    n_reads++;
    if (data_r_tb !== data) begin
      errors++;
      $display("ERROR READ MEM @ %h: expected_data=%h != data_r=%h", addr, data, data_r_tb);
    end
  endtask

  task automatic mem_write(input logic [`addr_width-1:0] addr, input logic [`width-1:0] data);
    en_w_n_tb = 1'b0; addr_w_tb = addr; data_w_tb = data;
    @(negedge clk);
    en_w_n_tb = 1'b1;
    @(negedge clk);          // write interface register of mem_mode 5
  endtask

  // data = expected data. Waits for data_r_a, so it does not depend on the read latency.
  task automatic mem_read(input logic [`addr_width-1:0] addr, input logic [`width-1:0] data);
    int wait_cyc;
    en_r_n_tb = 1'b0; addr_r_tb = addr;
    @(negedge clk);
    en_r_n_tb = 1'b1;
    wait_cyc  = 0;
    while (data_r_a_tb !== 1'b1 && wait_cyc < 4) begin
      @(negedge clk);
      wait_cyc++;
    end
    if (data_r_a_tb !== 1'b1) begin
      errors++;
      $display("ERROR READ MEM @ %h: data_r_a never went high", addr);
    end else compare(addr, data);
    @(negedge clk);
  endtask

  // one write and one read port access per clock, at random
  task automatic random_rw(input int cycles);
    logic [`width-1:0]      ref_mem [`depth];
    logic [`width-1:0]      exp_q [$];
    logic [`addr_width-1:0] adr_q [$];
    logic [`addr_width-1:0] last_w;
    logic                   last_we;
    logic [`addr_width-1:0] ra, wa;
    for (int i = 0; i < `depth; i++) begin
      ref_mem[i] = `width'($urandom);
      mem_write(.addr(`addr_width'(i)), .data(ref_mem[i]));
    end
    last_we = 1'b0; last_w = '0;
    for (int c = 0; c < cycles + 6; c++) begin
      if (data_r_a_tb === 1'b1) begin
        if (exp_q.size() == 0) begin
          errors++; $display("ERROR: unexpected data_r_a");
        end else begin
          compare(adr_q[0], exp_q[0]);
          void'(adr_q.pop_front()); void'(exp_q.pop_front());
        end
      end
      wa = `addr_width'($urandom); ra = `addr_width'($urandom);
      en_w_n_tb = (c >= cycles) || ($urandom_range(3) == 0);
      addr_w_tb = wa; data_w_tb = `width'($urandom);
      // do not read an address that is written now or was written in the last clock:
      // which value comes back then depends on mem_mode
      en_r_n_tb = (c >= cycles) || (ra == wa) || (last_we && ra == last_w)
                  || ($urandom_range(3) == 0);
      addr_r_tb = ra;
      if (!en_r_n_tb) begin adr_q.push_back(ra); exp_q.push_back(ref_mem[ra]); end
      if (!en_w_n_tb) ref_mem[wa] = data_w_tb;
      last_we = !en_w_n_tb; last_w = wa;
      @(negedge clk);
    end
    if (exp_q.size() != 0) begin
      errors++; $display("ERROR: %0d read(s) never returned data", exp_q.size());
    end
  endtask

  initial begin
    errors = 0; n_reads = 0;
    reset();

    // 1) guide sequence
    for (int i = 0; i < `depth; i++) mem_write(.addr(`addr_width'(i)), .data(`width'(8'ha0 + i)));
    repeat (5) @(negedge clk);
    for (int i = 0; i < `depth; i++) mem_read(.addr(`addr_width'(i)), .data(`width'(8'ha0 + i)));
    $display("guide sequence done, %0d read(s), %0d error(s)", n_reads, errors);

    // 2) spreadsheet: testdata/mem_test_data.* -> scripts/gen_mem_test.(py|pl)
    `include "mem_test_cases.sv"
    $display("spreadsheet cases done, %0d read(s), %0d error(s)", n_reads, errors);

    // 3) address/data present but en_w_n = 1: nothing may be written
    mem_write(.addr(3'h5), .data(8'h3c));
    addr_w_tb = 3'h5; data_w_tb = 8'hff;
    repeat (3) @(negedge clk);
    mem_read(.addr(3'h5), .data(8'h3c));

    // 4) random
    random_rw(1000);

    if (errors == 0) $display("TEST PASSED: mem, %0d reads checked", n_reads);
    else             $display("TEST FAILED: mem, %0d error(s)", errors);
    $finish;
  end
endprogram : test
