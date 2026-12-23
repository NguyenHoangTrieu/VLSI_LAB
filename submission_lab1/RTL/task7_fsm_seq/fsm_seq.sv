module fsm_seq (
  input  logic clk,
  input  logic rst_n,
  input  logic w,
  output logic z
);
  typedef enum logic [3:0] {
    S_A = 4'd0,
    S_B = 4'd1,
    S_C = 4'd2,
    S_D = 4'd3,
    S_E = 4'd4,
    S_F = 4'd5,
    S_G = 4'd6,
    S_H = 4'd7,
    S_I = 4'd8
  } state_t;

  state_t state, next_state;

  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) state <= S_A;
    else               state <= next_state;
  end

  always_comb begin
    case (state)
      S_A:     next_state = w ? S_F : S_B;
      S_B:     next_state = w ? S_F : S_C;
      S_C:     next_state = w ? S_F : S_D;
      S_D:     next_state = w ? S_F : S_E;
      S_E:     next_state = w ? S_F : S_E;
      S_F:     next_state = w ? S_G : S_B;
      S_G:     next_state = w ? S_H : S_B;
      S_H:     next_state = w ? S_I : S_B;
      S_I:     next_state = w ? S_I : S_B;
      default: next_state = S_A;
    endcase
  end

  assign z = (state == S_E) || (state == S_I);
endmodule : fsm_seq
