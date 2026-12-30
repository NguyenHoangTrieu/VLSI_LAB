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
    case (addr)
      5'd0:    data <= {MV_I,  3'd0, 9'h005};
      5'd1:    data <= {MV_I,  3'd1, 9'h1fd};
      5'd2:    data <= {ADD_R, 3'd0, 9'd1};
      5'd3:    data <= {MVT_I, 3'd2, 9'h012};
      5'd4:    data <= {ADD_I, 3'd2, 9'h034};
      5'd5:    data <= {MV_R,  3'd3, 9'd2};
      5'd6:    data <= {SUB_R, 3'd3, 9'd0};
      5'd7:    data <= {SUB_I, 3'd3, 9'h032};
      5'd8:    data <= {MV_I,  3'd4, 9'h0ff};
      5'd9:    data <= {ADD_I, 3'd4, 9'h001};
      5'd10:   data <= {MVT_I, 3'd5, 9'h080};
      5'd11:   data <= {SUB_I, 3'd5, 9'h001};
      5'd12:   data <= {MV_R,  3'd6, 9'd5};
      5'd13:   data <= {ADD_R, 3'd6, 9'd6};
      5'd14:   data <= {MV_I,  3'd7, 9'h1ff};
      5'd15:   data <= {SUB_R, 3'd7, 9'd7};
      default: data <= {MV_R,  3'd0, 9'd0};
    endcase
  end
endmodule : inst_mem
