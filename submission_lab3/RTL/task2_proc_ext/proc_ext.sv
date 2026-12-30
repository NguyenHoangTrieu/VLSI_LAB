module proc_ext (
  input  logic        mclock,
  input  logic        pclock,
  input  logic        resetn,
  input  logic        run,
  output logic        done,
  output logic [4:0]  addr,
  output logic [15:0] buswires
);
  logic [15:0] din;

  addr_counter #(.N(5)) u_counter (
    .clk   (mclock),
    .rst_n (resetn),
    .addr  (addr)
  );

  inst_mem u_mem (
    .clk  (mclock),
    .addr (addr),
    .data (din)
  );

  simple_proc u_proc (
    .clk      (pclock),
    .rst_n    (resetn),
    .din      (din),
    .run      (run),
    .done     (done),
    .buswires (buswires)
  );

endmodule : proc_ext
