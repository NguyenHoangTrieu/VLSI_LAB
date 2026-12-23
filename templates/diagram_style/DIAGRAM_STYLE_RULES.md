# DIAGRAM STYLE RULES: Block diagram · Clock/Reset tree · FSM

Version 1 · 2026-12-11 · Mẫu chuẩn: `projects/dob2bin/docs/dob2bin_architecture.drawio` (Version 1)
Generator mẫu: `templates/diagram_style/gen_architecture_template.py`

> Nguyên tắc gốc: **bố cục và cách trình bày theo datasheet TI**, còn **màu sắc, ký hiệu, tên gọi theo FOX-M4**.
> Mục tiêu: nhìn một lần là hiểu khối nào làm gì, tín hiệu đi từ đâu tới đâu. Tránh mọi thứ "trông như AI vẽ".

---

## 1. Quy tắc chung cho mọi trang

| # | Rule |
|---|------|
| G1 | Công cụ: draw.io (`.drawio`), mỗi sơ đồ là một page. Xuất kèm PNG mỗi page (scale 1.5, border 20). |
| G2 | **Title** góc trên bên phải, căn phải, màu xanh `#0000FF`, in đậm: dòng 1 `<PROJECT> - <TÊN SƠ ĐỒ>` (32 px, viết hoa), dòng 2 `Version N` (24 px). |
| G3 | **Không có dòng mô tả / subtitle / footer** dưới title hay dưới sơ đồ. Chỉ title + Version. |
| G4 | **Legend luôn ở góc trên bên trái**, gồm 2 khung viền cam nét đứt `#FF8000`: **Part Definition** (ô màu + tên loại khối, 2 cột) và **Signal Definition** (tên tín hiệu tô màu + đoạn line cùng màu). |
| G5 | Legend cách sơ đồ chính một khoảng trống rõ ràng (~60 px). Không bao giờ để legend chạm hoặc đè lên sơ đồ. |
| G6 | **Mỗi mục trong legend một màu riêng.** Không có hai loại khối hay hai loại tín hiệu dùng chung màu. Màu chỉ được dùng đúng ý nghĩa trong legend. |
| G7 | Trang nào có từ 2 sơ đồ riêng trở lên (vd clock tree + reset tree + timing) thì **mỗi sơ đồ có một viền nét đứt xám** `#595959`, `dashPattern=8 4`, kèm tên sơ đồ in đậm ở góc trên trái của viền. Trang chỉ có 1 sơ đồ thì không đóng khung thừa. |
| G8 | **Gọn**: không để khoảng trống lớn vô nghĩa, kích thước page vừa với nội dung. |
| G9 | Font Helvetica/Arial mặc định của draw.io. Tên khối 12 px đậm, refdes/file 10 px, tên tín hiệu 10 px, chữ trong bảng 10 px. |
| G10 | Bảng kiểu TI: header nền xám `#D9D9D9` chữ đậm, ô trắng, viền đen 1 px, cột đầu chữ đậm, tiêu đề bảng in đậm phía trên bên trái. |
| G11 | **Không chữ nào được đè lên khối, line, mũi tên hay chữ khác.** Bắt buộc render PNG và soi lại từng trang trước khi giao. |
| G12 | Vẽ phải đúng kỹ thuật với target thật. Không bịa thêm khối/linh kiện không tồn tại (vd buffer clock tự thêm). |

## 2. Bảng màu (FOX-M4)

### 2.1 Part Definition (fill khối, viền đen 1.5 px)

| Loại khối | Fill | Ví dụ |
|---|---|---|
| Interface (UART, SPI, I2C...) | `#DAE8FC` xanh nhạt | uart_rx, uart_tx |
| Datapath | `#CCFF99` xanh lá nhạt | parser, bcd2bin |
| Checker / validator | `#FFF2CC` vàng kem | date_validator |
| Control (FSM, sequencer, ROM điều khiển) | `#F8CECC` hồng | ctrl_fsm, resp_gen |
| Register / storage | `#E5CCFF` tím nhạt | output register, FIFO |
| Clock generation | `#FFCC99` cam nhạt | OSC, CLKCTRL/PLL, baud_gen |
| Reset | `#FFD966` vàng đậm | reset_sync |
| Other / user I/O | `#E2E2E2` xám | LED, debounce |
| Thêm loại mới | `#B8E6E0` teal, rồi chọn màu pastel khác chưa dùng | |

### 2.2 Signal Definition (màu line + màu chữ tên tín hiệu)

| Loại tín hiệu | Màu | Kiểu line |
|---|---|---|
| Data bus | `#0000FF` xanh dương | liền, kèm bus slash `xN` |
| Control / status | `#00B050` xanh lá | liền |
| Clock | `#CC00CC` tím hồng | liền |
| Clock enable / tick | `#7030A0` tím | **nét đứt** |
| Reset | `#FF8000` cam | liền |
| Pin I/O / board net | `#000000` đen | liền |
| Power | `#FF0000` đỏ | chân nguồn + chữ đỏ |

## 3. Functional Block Diagram (trang 1)

| # | Rule |
|---|------|
| B1 | Bố cục kiểu datasheet TI: một khung chip/top (viền đen, tên top module góc trên trái, vd `U0 dob2bin_top.v`), các khối vuông góc (không bo tròn) bên trong. |
| B2 | Pin vẽ trên viền khung bằng **ô vuông trắng 12×12**, nhãn `TÊN_PIN (PIN_xx)`: tên đậm, số chân xám. Input bên trái, output bên phải, nguồn/GND ở cạnh dưới (chữ đỏ). |
| B3 | Mỗi khối ghi 3 dòng: **Tên chức năng** (đậm) / `Ux · file.v` (nhỏ) / chức năng ngắn gọn (vd `2-FF sync, 16× oversample, 8N1`). Nhìn là biết khối làm gì. |
| B4 | Đánh refdes `U1, U2...` cho mọi khối, khớp với HANDOFF. |
| B5 | Sắp khối theo **cột đều nhau** (cùng x, cùng độ rộng), luồng dữ liệu chính trái → phải: input → xử lý → output. |
| B6 | **Mọi đường dẫn phải có đích là một khối hoặc một pin.** Không có dây treo lơ lửng, không có nhãn net cụt (clk, rst_n...). |
| B7 | clk/rst_n toàn cục **không** vẽ tỏa ra từng khối ở trang này; chỉ vẽ pin vào khối Clock & Reset. Phân phối clock/reset vẽ ở trang Clock & Reset Tree. |
| B8 | Dây giữa các khối là **đường thẳng ngang**, nối giữa các port cùng độ cao. Tránh đường cong, tránh chéo. Nếu buộc phải rẽ thì rẽ vuông góc trong một "hành lang" riêng giữa hai cột. |
| B9 | Mũi tên nhỏ kiểu block, line 1.5 px. Tên tín hiệu nhỏ (10 px) đặt **phía trên** line, cùng màu line. Bus có gạch chéo `/` + `xN` gần đầu mũi tên. |
| B10 | Các port trên cùng một cạnh khối cách đều nhau, dây vào/ra canh thẳng hàng. Không ô to ô nhỏ lộn xộn. |
| B11 | Clock enable (tick) vẽ nét đứt tím, đi trong hành lang giữa cột, có chấm nối (dot) tại điểm rẽ nhánh. |

## 4. Clock & Reset Tree (trang 2)

| # | Rule |
|---|------|
| C1 | Hai sơ đồ riêng **Clock tree** và **Reset tree** đặt cạnh nhau, mỗi cái một viền nét đứt (G7). Không vẽ khung chip quanh clock tree. |
| C2 | Clock tree vẽ đúng phần cứng thật. Với Cyclone IV: `OSC (on board) → CLK pin (PIN_xx) → Clock Control (CLKCTRL → GCLK, built-in) → trục GCLK → các khối lá`. Có PLL thì thêm khối PLL giữa pin và CLKCTRL. |
| C3 | **Không vẽ buffer tự bịa** giữa trục và từng khối. Mạng GCLK là mạng có sẵn, low-skew, đã gồm buffer bên trong; ghi nhãn `GCLK network (global, low-skew)` cạnh trục, không đè lên khối. |
| C4 | Trục clock là line dọc màu clock, mỗi nhánh rẽ ngang có dot tại điểm rẽ và mũi tên vào khối lá. Khối lá tô đúng màu loại khối, ghi tên + refdes. |
| C5 | Clock enable (vd tick16) vẽ riêng: nét đứt tím từ khối tạo tick tới các khối dùng nó, ghi tần số (vd `tick16 (CE) 1.852 MHz`). Ghi rõ đây là clock enable, không phải clock riêng. |
| C6 | Reset tree: `RST_N pin → Reset Synchronizer (async assert, sync release) → trục reset cam → khối lá`. |
| C7 | Dưới hai sơ đồ là **bảng clock/reset** kiểu TI: Signal / Source / Frequency / Period-width / Loads / Note. |
| C8 | Dưới cùng là **Timing** (viền nét đứt riêng): waveform clk và tick, có kích thước chu kỳ (vd `20 ns`, `27 clk = 540 ns`). |

## 5. Control FSM (trang 3)

| # | Rule |
|---|------|
| F1 | Vẽ **FSM điều khiển chính của hệ thống** (control FSM), không vẽ FSM của logic con đơn giản. FSM con mô tả bằng chữ trong HANDOFF. |
| F2 | Dạng state diagram chuẩn sách VLSI (Harris & Harris, MIT 6.004): **bubble tròn**, trong bubble ghi tên state (đậm), mã nhị phân (xám), output Moore. |
| F3 | **Mỗi state một màu riêng**, legend Part Definition liệt kê từng state. |
| F4 | Mũi tên **reset** màu đỏ, chữ `reset`, đi vào state khởi tạo từ chỗ trống. |
| F5 | Mỗi cung ghi điều kiện chuyển (`date_ok`, `!date_ok`, `1` cho chuyển vô điều kiện), nền chữ trắng để không bị line cắt. |
| F6 | **Self-loop là vòng cong tròn** (curved, 3 điểm), đặt ở phía có chỗ trống, không dùng vòng góc cạnh/tam giác. |
| F7 | Cung quay về dài (vd WAIT_TX → IDLE) đi vòng phía trên bằng đường vuông góc, không cắt qua bubble khác. |
| F8 | Bố cục gọn: luồng chính chạy ngang hàng trên, nhánh lỗi hàng dưới. Không để khoảng trống lớn. |
| F9 | Bên phải sơ đồ có 2 bảng: **State encoding / Moore outputs** (State, S[n:0], từng output; có dòng mã không dùng → IDLE) và **State transitions** (Current, Condition, Next, Prio). |

## 6. Checklist trước khi giao

- [ ] Title đúng tên + `Version N`, không subtitle/footer.
- [ ] Legend góc trên trái, cách sơ đồ ~60 px, mỗi mục một màu khác nhau.
- [ ] Mọi line có khối/pin đích; không dây treo.
- [ ] Không chữ đè khối, line, chữ khác (soi PNG từng trang).
- [ ] Trang có nhiều sơ đồ thì mỗi sơ đồ có viền nét đứt.
- [ ] Khối có tên + Ux · file.v + chức năng; refdes khớp HANDOFF.
- [ ] Clock tree đúng phần cứng thật, không buffer bịa.
- [ ] FSM là control FSM chính, self-loop cong tròn, có 2 bảng.
- [ ] Xuất `.drawio` + PNG từng page; lưu vào `projects/<name>/docs/`, đẩy lên Drive.

## 7. Cách gen lại (tham khảo kỹ thuật)

- Sơ đồ được sinh bằng script Python ghi thẳng XML draw.io (bản mẫu: `gen_architecture_template.py`). Copy script, thay dữ liệu khối/tín hiệu/state, giữ nguyên các hàm `Page.title`, `Page.legend`, `Page.body_shift`, `blk`, `arrow`, `pin`, `bubble`, `arc`, `table`.
- Render PNG: `xvfb-run -a drawio -x -f png --scale 1.5 --border 20 --page-index N -o out.png in.drawio --no-sandbox` (page-index đếm từ 1).
