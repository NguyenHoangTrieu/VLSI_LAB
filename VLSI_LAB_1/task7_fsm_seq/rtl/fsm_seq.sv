// Lab1 - Task 7: Moore FSM detecting 4 equal consecutive inputs (state diagram A..I of the lab guide)
//   A : reset state
//   B,C,D,E : 1,2,3,4 consecutive 0s    (E: z=1, stays in E while w=0)
//   F,G,H,I : 1,2,3,4 consecutive 1s    (I: z=1, stays in I while w=1)
// z=1 for the patterns 00000, 10000, 11111, 01111 (the 5th clock is where z is already visible).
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

  // state register (asynchronous active-low reset)
  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) state <= S_A;
    else               state <= next_state;
  end

  // next-state logic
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

  // Moore output
  assign z = (state == S_E) || (state == S_I);
endmodule : fsm_seq
