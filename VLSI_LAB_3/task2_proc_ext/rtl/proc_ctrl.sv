// Lab3 - control unit (FSM), guide page 54.
//        T0      T1                       T2                        T3
// mv     IRin    select rY/IR, rXin, Done
// mvt    IRin    select IR,    rXin, Done
// add    IRin    select rX,    Ain        select rY/IR, Gin         select G, rXin, Done
// sub    IRin    select rX,    Ain        select rY/IR, AddSub, Gin select G, rXin, Done
// The FSM waits in T0 until run = 1. An undefined opcode ends in T1 and writes nothing.
module proc_ctrl (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        run,
  input  logic [3:0]  op,        // ir[15:12]
  input  logic [2:0]  rx,        // ir[11:9]
  input  logic [2:0]  ry,        // ir[2:0]
  output logic        ir_in,
  output logic [7:0]  r_in,      // one write enable per register, r_in[0] = r0
  output logic        a_in,
  output logic        g_in,
  output logic        add_sub,   // 0 = add, 1 = sub
  output logic [3:0]  select,    // 0..7 = r0..r7, others below
  output logic        done
);
  localparam logic [3:0] SEL_G     = 4'd8;
  localparam logic [3:0] SEL_IMM   = 4'd9;    // sign-extended D[8:0]
  localparam logic [3:0] SEL_IMM_T = 4'd10;   // D[7:0] in the upper byte (mvt)

  typedef enum logic [1:0] {T0 = 2'd0, T1 = 2'd1, T2 = 2'd2, T3 = 2'd3} state_t;
  state_t state, next_state;

  logic       is_mv, is_mvt, is_sub, is_arith;
  logic [3:0] sel_op2;
  logic       rx_in;

  assign is_mv    = (op[3:1] == 3'b000);
  assign is_mvt   = (op == 4'b0011);
  assign is_sub   = (op[3:1] == 3'b011);
  assign is_arith = (op[3:1] == 3'b010) || is_sub;
  assign sel_op2  = op[0] ? SEL_IMM : {1'b0, ry};    // op[0] = 1: immediate

  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) state <= T0;
    else               state <= next_state;
  end

  always_comb begin
    case (state)
      T0:      next_state = run ? T1 : T0;
      T1:      next_state = is_arith ? T2 : T0;
      T2:      next_state = T3;
      T3:      next_state = T0;
      default: next_state = T0;
    endcase
  end

  always_comb begin
    ir_in   = 1'b0;
    rx_in   = 1'b0;
    a_in    = 1'b0;
    g_in    = 1'b0;
    add_sub = 1'b0;
    select  = {1'b0, rx};
    done    = 1'b0;
    case (state)
      T0: ir_in = run;
      T1: begin
        if (is_arith) begin
          a_in = 1'b1;
        end else begin
          select = is_mvt ? SEL_IMM_T : sel_op2;
          rx_in  = is_mv || is_mvt;
          done   = 1'b1;
        end
      end
      T2: begin
        select  = sel_op2;
        add_sub = is_sub;
        g_in    = 1'b1;
      end
      T3: begin
        select = SEL_G;
        rx_in  = 1'b1;
        done   = 1'b1;
      end
      default: done = 1'b0;
    endcase
  end

  assign r_in = rx_in ? (8'b0000_0001 << rx) : 8'b0000_0000;

endmodule : proc_ctrl
