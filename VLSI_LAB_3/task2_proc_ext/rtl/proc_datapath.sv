// Lab3 - datapath, guide page 53: IR, r0..r7, A, G, adder/subtracter and the bus multiplexer.
module proc_datapath (
  input  logic        clk,
  input  logic        rst_n,
  input  logic [15:0] din,
  input  logic        ir_in,
  input  logic [7:0]  r_in,
  input  logic        a_in,
  input  logic        g_in,
  input  logic        add_sub,
  input  logic [3:0]  select,
  output logic [3:0]  op,
  output logic [2:0]  rx,
  output logic [2:0]  ry,
  output logic [15:0] buswires
);
  logic [7:0][15:0] r;
  logic [15:0]      ir, a, g, alu;

  assign op = ir[15:12];
  assign rx = ir[11:9];
  assign ry = ir[2:0];

  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) begin
      ir <= '0;
      a  <= '0;
      g  <= '0;
    end else begin
      if (ir_in) ir <= din;
      if (a_in)  a  <= buswires;
      if (g_in)  g  <= alu;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (rst_n == 1'b0) begin
      r <= '0;
    end else begin
      for (int i = 0; i < 8; i++) begin
        if (r_in[i]) r[i] <= buswires;
      end
    end
  end

  assign alu = add_sub ? (a - buswires) : (a + buswires);

  always_comb begin
    case (select)
      4'd0:    buswires = r[0];
      4'd1:    buswires = r[1];
      4'd2:    buswires = r[2];
      4'd3:    buswires = r[3];
      4'd4:    buswires = r[4];
      4'd5:    buswires = r[5];
      4'd6:    buswires = r[6];
      4'd7:    buswires = r[7];
      4'd8:    buswires = g;
      4'd9:    buswires = {{7{ir[8]}}, ir[8:0]};   // #D, sign-extended
      4'd10:   buswires = {ir[7:0], 8'h00};        // mvt: rX[15:8] = D[7:0]
      default: buswires = 16'h0000;
    endcase
  end

endmodule : proc_datapath
