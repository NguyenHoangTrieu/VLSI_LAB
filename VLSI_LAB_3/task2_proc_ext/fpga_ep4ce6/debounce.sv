// Synchronizer + debouncer for an active-low button. pressed changes once per press / release.
module debounce #(
  parameter int BITS = 20
) (
  input  logic clk,
  input  logic rst_n,
  input  logic key_n,
  output logic pressed
);
  logic [1:0]      sync;
  logic [BITS-1:0] cnt;

  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) begin
      sync    <= 2'b00;
      cnt     <= '0;
      pressed <= 1'b0;
    end else begin
      sync <= {sync[0], ~key_n};
      if (sync[1] == pressed) cnt <= '0;
      else begin
        cnt <= cnt + 1'b1;
        if (&cnt) pressed <= sync[1];
      end
    end
  end
endmodule : debounce
