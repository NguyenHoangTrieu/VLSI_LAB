// Lab1 - Task 3-1: hexadecimal digit -> 7-segment LED decoder
// led_7_out[6:0] = {seg6, seg5, seg4, seg3, seg2, seg1, seg0}; 1: ON, 0: OFF
//        seg0
//      -------
//  seg5|      |seg1
//      | seg6 |
//      -------
//  seg4|      |seg2
//      | seg3 |
//      -------
module hex2led7 (
  input  logic [3:0] hex_in,
  output logic [6:0] led_7_out
);
  always_comb begin
    case (hex_in)
      4'h0:    begin led_7_out = 7'b011_1111; end  // 0
      4'h1:    begin led_7_out = 7'b000_0110; end  // 1
      4'h2:    begin led_7_out = 7'b101_1011; end  // 2
      4'h3:    begin led_7_out = 7'b100_1111; end  // 3
      4'h4:    begin led_7_out = 7'b110_0110; end  // 4
      4'h5:    begin led_7_out = 7'b110_1101; end  // 5
      4'h6:    begin led_7_out = 7'b111_1101; end  // 6
      4'h7:    begin led_7_out = 7'b000_0111; end  // 7
      4'h8:    begin led_7_out = 7'b111_1111; end  // 8
      4'h9:    begin led_7_out = 7'b110_1111; end  // 9
      4'hA:    begin led_7_out = 7'b111_0111; end  // A
      4'hB:    begin led_7_out = 7'b111_1100; end  // b
      4'hC:    begin led_7_out = 7'b011_1001; end  // C
      4'hD:    begin led_7_out = 7'b101_1110; end  // d
      4'hE:    begin led_7_out = 7'b111_1001; end  // E
      4'hF:    begin led_7_out = 7'b111_0001; end  // F
      default: begin led_7_out = 7'b000_0000; end
    endcase
  end
endmodule : hex2led7
