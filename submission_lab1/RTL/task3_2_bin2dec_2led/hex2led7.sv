module hex2led7 (
  input  logic [3:0] hex_in,
  output logic [6:0] led_7_out
);
  always_comb begin
    case (hex_in)
      4'h0:    begin led_7_out = 7'b011_1111; end
      4'h1:    begin led_7_out = 7'b000_0110; end
      4'h2:    begin led_7_out = 7'b101_1011; end
      4'h3:    begin led_7_out = 7'b100_1111; end
      4'h4:    begin led_7_out = 7'b110_0110; end
      4'h5:    begin led_7_out = 7'b110_1101; end
      4'h6:    begin led_7_out = 7'b111_1101; end
      4'h7:    begin led_7_out = 7'b000_0111; end
      4'h8:    begin led_7_out = 7'b111_1111; end
      4'h9:    begin led_7_out = 7'b110_1111; end
      4'hA:    begin led_7_out = 7'b111_0111; end
      4'hB:    begin led_7_out = 7'b111_1100; end
      4'hC:    begin led_7_out = 7'b011_1001; end
      4'hD:    begin led_7_out = 7'b101_1110; end
      4'hE:    begin led_7_out = 7'b111_1001; end
      4'hF:    begin led_7_out = 7'b111_0001; end
      default: begin led_7_out = 7'b000_0000; end
    endcase
  end
endmodule : hex2led7
