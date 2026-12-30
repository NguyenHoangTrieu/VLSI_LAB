// Lab3 extension - instruction memory, 32 x 16 bits, synchronous read. Edit the program below.
module inst_mem (
  input  logic        clk,
  input  logic [4:0]  addr,
  output logic [15:0] data
);
  localparam logic [3:0] MV_R  = 4'b0000;
  localparam logic [3:0] MV_I  = 4'b0001;
  localparam logic [3:0] MVT_I = 4'b0011;
  localparam logic [3:0] ADD_R = 4'b0100;
  localparam logic [3:0] ADD_I = 4'b0101;
  localparam logic [3:0] SUB_R = 4'b0110;
  localparam logic [3:0] SUB_I = 4'b0111;

  always_ff @(posedge clk) begin
    case (addr)                                //                    result
      5'd0:    data <= {MV_I,  3'd0, 9'h005};  // mv  r0, #5         0005
      5'd1:    data <= {MV_I,  3'd1, 9'h1fd};  // mv  r1, #-3        fffd
      5'd2:    data <= {ADD_R, 3'd0, 9'd1};    // add r0, r1         0002
      5'd3:    data <= {MVT_I, 3'd2, 9'h012};  // mvt r2, #12h       1200
      5'd4:    data <= {ADD_I, 3'd2, 9'h034};  // add r2, #34h       1234
      5'd5:    data <= {MV_R,  3'd3, 9'd2};    // mv  r3, r2         1234
      5'd6:    data <= {SUB_R, 3'd3, 9'd0};    // sub r3, r0         1232
      5'd7:    data <= {SUB_I, 3'd3, 9'h032};  // sub r3, #32h       1200
      5'd8:    data <= {MV_I,  3'd4, 9'h0ff};  // mv  r4, #255       00ff
      5'd9:    data <= {ADD_I, 3'd4, 9'h001};  // add r4, #1         0100
      5'd10:   data <= {MVT_I, 3'd5, 9'h080};  // mvt r5, #80h       8000
      5'd11:   data <= {SUB_I, 3'd5, 9'h001};  // sub r5, #1         7fff
      5'd12:   data <= {MV_R,  3'd6, 9'd5};    // mv  r6, r5         7fff
      5'd13:   data <= {ADD_R, 3'd6, 9'd6};    // add r6, r6         fffe
      5'd14:   data <= {MV_I,  3'd7, 9'h1ff};  // mv  r7, #-1        ffff
      5'd15:   data <= {SUB_R, 3'd7, 9'd7};    // sub r7, r7         0000
      default: data <= {MV_R,  3'd0, 9'd0};    // mv  r0, r0  (no operation)
    endcase
  end
endmodule : inst_mem
