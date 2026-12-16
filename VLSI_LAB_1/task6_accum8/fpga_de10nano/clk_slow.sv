// Clock divider for demos: 50 MHz / 2^BITS (BITS=25 -> ~1.5 Hz) so that LEDs are visible.
module clk_slow #(
  parameter int BITS = 25
) (
  input  logic clk_in,
  input  logic rst_n,
  output logic clk_out
);
  logic [BITS-1:0] cnt;
  always_ff @(posedge clk_in or negedge rst_n) begin
    if (rst_n == 1'b0) cnt <= '0;
    else               cnt <= cnt + 1'b1;
  end
  assign clk_out = cnt[BITS-1];
endmodule : clk_slow
