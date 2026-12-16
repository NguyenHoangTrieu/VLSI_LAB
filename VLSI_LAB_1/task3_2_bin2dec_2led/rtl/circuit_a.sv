// Circuit A: a = v - 10 for v in 10..15 (result 0..5); don't-care (0) for v < 10
module circuit_a (
  input  logic [3:0] v,
  output logic [3:0] a
);
  always_comb begin
    case (v)
      4'd10:   begin a = 4'd0; end
      4'd11:   begin a = 4'd1; end
      4'd12:   begin a = 4'd2; end
      4'd13:   begin a = 4'd3; end
      4'd14:   begin a = 4'd4; end
      4'd15:   begin a = 4'd5; end
      default: begin a = 4'd0; end
    endcase
  end
endmodule : circuit_a
