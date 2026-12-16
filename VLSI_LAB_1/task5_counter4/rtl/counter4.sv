// Lab1 - Task 5: 4-bit up counter, asynchronous active-low reset
module counter4 (
  input  logic       clk,
  input  logic       rst_n,
  output logic [3:0] count
);
  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) begin
      count <= 4'd0;
    end else begin
      count <= count + 4'd1;
    end
  end
endmodule : counter4
