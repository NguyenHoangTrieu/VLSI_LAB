// Sends "AA RRRR\r\n" (hex) on send = 1, 8N1. send is ignored while a line is being sent.
module uart_report #(
  parameter int BAUD_DIV = 434
) (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        send,
  input  logic [7:0]  addr,
  input  logic [15:0] value,
  output logic        tx
);
  localparam int N_BITS = 90;                    // 9 characters x 10 bits

  logic [N_BITS-1:0] sh;
  logic [6:0]        n_left;
  logic [15:0]       baud;

  function automatic logic [9:0] frame(input logic [7:0] c);
    return {1'b1, c, 1'b0};                      // stop, data, start (sent LSB first)
  endfunction

  function automatic logic [9:0] hex(input logic [3:0] d);
    return frame((d < 4'd10) ? (8'h30 + {4'd0, d}) : (8'h37 + {4'd0, d}));
  endfunction

  assign tx = sh[0];

  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) begin
      sh     <= '1;
      n_left <= '0;
      baud   <= '0;
    end else if (n_left == 7'd0) begin
      if (send) begin
        sh     <= {frame(8'h0a), frame(8'h0d), hex(value[3:0]), hex(value[7:4]), hex(value[11:8]),
                   hex(value[15:12]), frame(8'h20), hex(addr[3:0]), hex(addr[7:4])};
        n_left <= 7'(N_BITS);
        baud   <= '0;
      end
    end else if (baud == 16'(BAUD_DIV - 1)) begin
      baud   <= '0;
      sh     <= {1'b1, sh[N_BITS-1:1]};
      n_left <= n_left - 7'd1;
    end else begin
      baud <= baud + 16'd1;
    end
  end
endmodule : uart_report
