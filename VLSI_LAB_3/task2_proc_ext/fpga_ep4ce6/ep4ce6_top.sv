// Core board EP4CE6E22C8 wrapper for the Lab 3 extension, stepped by hand.
// RESET button = resetn, KEY1 = mclock (press: fetch the next instruction), KEY2 = pclock (press: one
// processor clock). run is always 1. LED1 = done, LED2 = bus[0].
// Each time an instruction reaches done, the UART (115200 8N1) sends "AA RRRR": address and result in hex.
module ep4ce6_top #(
  parameter int DEB_BITS = 20,        // button must be stable for 2^20 clocks = 21 ms
  parameter int BAUD_DIV = 434        // 50 MHz / 115200
) (
  input  logic       clk_50m,
  input  logic       rst_btn_n,
  input  logic       key1_n,
  input  logic       key2_n,
  output logic [1:0] led_n,
  output logic       uart_tx
);
  logic [1:0]  rst_sync;
  logic        rst_n, mclock, pclock, done;
  logic [4:0]  addr, addr_exec;
  logic [15:0] buswires;
  logic [7:0]  pclock_dly;

  always_ff @(posedge clk_50m or negedge rst_btn_n) begin
    if (rst_btn_n == 1'b0) rst_sync <= 2'b00;
    else                   rst_sync <= {rst_sync[0], 1'b1};
  end
  assign rst_n = rst_sync[1];

  debounce #(.BITS(DEB_BITS)) u_deb1 (.clk(clk_50m), .rst_n(rst_n), .key_n(key1_n), .pressed(mclock));
  debounce #(.BITS(DEB_BITS)) u_deb2 (.clk(clk_50m), .rst_n(rst_n), .key_n(key2_n), .pressed(pclock));

  proc_ext u_proc_ext (
    .mclock   (mclock),
    .pclock   (pclock),
    .resetn   (rst_n),
    .run      (1'b1),
    .done     (done),
    .addr     (addr),
    .buswires (buswires)
  );

  assign led_n     = ~{buswires[0], done};
  assign addr_exec = addr - 5'd1;               // the counter already points to the next instruction

  // report a few clocks after the pclock edge, when done and the bus are stable
  always_ff @(posedge clk_50m or negedge rst_n) begin
    if (rst_n == 1'b0) pclock_dly <= '0;
    else               pclock_dly <= {pclock_dly[6:0], pclock};
  end

  uart_report #(.BAUD_DIV(BAUD_DIV)) u_report (
    .clk    (clk_50m),
    .rst_n  (rst_n),
    .send   (pclock_dly[6] && !pclock_dly[7] && done),
    .addr   ({3'b000, addr_exec}),
    .value  (buswires),
    .tx     (uart_tx)
  );
endmodule : ep4ce6_top
