// Lab3 extension - address counter: next instruction address on every mclock edge (wraps around).
module addr_counter #(
  parameter int N = 5
) (
  input  logic         clk,
  input  logic         rst_n,
  output logic [N-1:0] addr
);
  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) addr <= '0;
    else               addr <= addr + {{(N-1){1'b0}}, 1'b1};
  end
endmodule : addr_counter
