// Lab1 - Task 3-2 (Method 2): one case statement gives both decimal digits
module bin2dec_2led_m2 (
  input  logic [3:0] v,
  output logic [6:0] d1_led,
  output logic [6:0] d0_led
);
  logic [3:0] d1, d0;

  always_comb begin
    case (v)
      4'd0:    begin d1 = 4'd0; d0 = 4'd0; end
      4'd1:    begin d1 = 4'd0; d0 = 4'd1; end
      4'd2:    begin d1 = 4'd0; d0 = 4'd2; end
      4'd3:    begin d1 = 4'd0; d0 = 4'd3; end
      4'd4:    begin d1 = 4'd0; d0 = 4'd4; end
      4'd5:    begin d1 = 4'd0; d0 = 4'd5; end
      4'd6:    begin d1 = 4'd0; d0 = 4'd6; end
      4'd7:    begin d1 = 4'd0; d0 = 4'd7; end
      4'd8:    begin d1 = 4'd0; d0 = 4'd8; end
      4'd9:    begin d1 = 4'd0; d0 = 4'd9; end
      4'd10:   begin d1 = 4'd1; d0 = 4'd0; end
      4'd11:   begin d1 = 4'd1; d0 = 4'd1; end
      4'd12:   begin d1 = 4'd1; d0 = 4'd2; end
      4'd13:   begin d1 = 4'd1; d0 = 4'd3; end
      4'd14:   begin d1 = 4'd1; d0 = 4'd4; end
      4'd15:   begin d1 = 4'd1; d0 = 4'd5; end
      default: begin d1 = 4'd0; d0 = 4'd0; end
    endcase
  end

  hex2led7 u_hex_d1 (.hex_in(d1), .led_7_out(d1_led));
  hex2led7 u_hex_d0 (.hex_in(d0), .led_7_out(d0_led));
endmodule : bin2dec_2led_m2
