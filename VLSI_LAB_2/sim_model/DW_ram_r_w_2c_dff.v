// NOT the Synopsys file. Simple stand-in for DW_ram_r_w_2c_dff, used only by check_all.sh
// (Verilator) on machines without DesignWare. On the server VCS uses the real DesignWare model.
// Assumed meaning of mem_mode: bit 0 = register on read data, bit 1 = register on read address,
// bit 2 = register on the write interface. Assumed rst_mode 0 = reset also clears the array.
module DW_ram_r_w_2c_dff #(
  parameter width = 8, parameter depth = 8, parameter addr_width = 3,
  parameter mem_mode = 1, parameter rst_mode = 0
) (
  input                       clk_w, rst_w_n, init_w_n, en_w_n,
  input      [addr_width-1:0] addr_w,
  input      [width-1:0]      data_w,
  input                       clk_r, rst_r_n, init_r_n, en_r_n,
  input      [addr_width-1:0] addr_r,
  output                      data_r_a,
  output     [width-1:0]      data_r
);
  localparam [2:0] MODE = mem_mode;
  integer i;
  reg [width-1:0] mem [0:depth-1];

  reg we_q; reg [addr_width-1:0] aw_q; reg [width-1:0] dw_q;
  wire                  we = MODE[2] ? we_q : ~en_w_n;
  wire [addr_width-1:0] aw = MODE[2] ? aw_q : addr_w;
  wire [width-1:0]      dw = MODE[2] ? dw_q : data_w;
  always @(posedge clk_w or negedge rst_w_n)
    if (!rst_w_n) begin
      we_q <= 0; aw_q <= 0; dw_q <= 0;
      if (rst_mode == 0) for (i = 0; i < depth; i = i + 1) mem[i] <= 0;
    end else if (!init_w_n) begin
      we_q <= 0;
    end else begin
      we_q <= ~en_w_n; aw_q <= addr_w; dw_q <= data_w;
      if (we) mem[aw] <= dw;
    end

  reg re_q; reg [addr_width-1:0] ar_q;
  wire                  re = MODE[1] ? re_q : ~en_r_n;
  wire [addr_width-1:0] ar = MODE[1] ? ar_q : addr_r;
  reg ra_q; reg [width-1:0] dr_q;
  always @(posedge clk_r or negedge rst_r_n)
    if (!rst_r_n) begin
      re_q <= 0; ar_q <= 0; ra_q <= 0; dr_q <= 0;
    end else if (!init_r_n) begin
      re_q <= 0; ra_q <= 0;
    end else begin
      re_q <= ~en_r_n;
      if (!en_r_n) ar_q <= addr_r;
      ra_q <= re;
      if (re) dr_q <= mem[ar];
    end
  assign data_r_a = MODE[0] ? ra_q : re;
  assign data_r   = MODE[0] ? dr_q : mem[ar];
endmodule
