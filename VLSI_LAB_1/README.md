# VLSI Lab 1 - Basic logics (SystemVerilog RTL)

Làm theo `VGU_ECE_MEE_VLSI_Design_SVRTL_LabGuide.pdf`, phần Lab 1 (7 task, tách thành 9 folder). Mỗi task có RTL, testbench tự kiểm tra, script VCS và project Quartus cho DE10-Nano. Chưa nạp board. Nhật ký chi tiết từng bước nằm trong [WORKLOG.md](WORKLOG.md).

## Tình trạng

| Việc | Kết quả |
|---|---|
| Mô phỏng tự kiểm tra (Verilator 5) | 9 trên 9 bộ test `TEST PASSED`. Cố ý sửa sai RTL thì test báo `TEST FAILED` |
| Lint `-Wall` cho `rtl/` (Verilator, thay Spyglass) | Sạch |
| Synthesis Quartus Lite 23.1, Cyclone IV EP4CE6E22C8 | 14 module qua, 0 lỗi |
| Compile DE10-Nano (Cyclone V 5CSEBA6U23I7) | 9 task qua, 0 lỗi |
| VCS, Verdi, Spyglass | Chưa chạy (chỉ có trên server trường). Các file `run_vcs` viết theo guide, chưa chạy thử |
| Nạp board DE10-Nano | Chưa làm (chưa có board) |

## Các task

| Folder | Nội dung | Top để synthesis |
|---|---|---|
| `task1_mux2to1` | Mux 2-to-1: `assign` và `always_comb` | `mux2to1`, `mux2to1_comb` |
| `task2_mux4to1` | Mux 4-to-1: `case` và `d[s]` | `mux4to1`, `mux4to1_idx` |
| `task3_1_hex2led7` | Giải mã hex sang LED 7 đoạn (16 giá trị) | `hex2led7` |
| `task3_2_bin2dec_2led` | Số 4-bit sang 2 LED 7 đoạn (thập phân 00..15): M1 theo sơ đồ khối (so sánh >9, circuit A, mux), M2 dùng `case` | `bin2dec_2led_m1`, `bin2dec_2led_m2` |
| `task4_1_adder4` | Full adder 1-bit, bộ cộng 4-bit ripple (4 FA) và dùng toán tử `+` | `adder4_fa`, `adder4` |
| `task4_3_mult4x4` | Nhân 4x4 ra 8-bit: dùng FA 1-bit và dùng bộ cộng n-bit | `mult4x4_fa`, `mult4x4_addn` |
| `task5_counter4` | Bộ đếm 4-bit, reset bất đồng bộ mức thấp | `counter4` |
| `task6_accum8` | Bộ tích luỹ 8-bit S = S + A, cờ carry và overflow | `accum8` |
| `task7_fsm_seq` | FSM Moore (A..I theo sơ đồ trong guide), z = 1 khi có 4 bit liên tiếp bằng nhau | `fsm_seq` |

Mỗi folder theo cấu trúc guide: `rtl/`, `include/`, `test.sv` (program), `<tên>_test_top.sv`, `run_vcs`, và `fpga_de10nano/`.
Các file dùng chung (`fa.sv`, `hex2led7.sv`) được chép vào từng task để mỗi folder chạy độc lập.

## Cách chạy

- **Server có Synopsys:** vào từng task, `chmod +x run_vcs && ./run_vcs`, rồi `verdi -ssf <tên>.fsdb`. Spyglass: thêm các file trong `rtl/`, bật `set_option enableSV yes`, chạy goal lint như Step 8 của guide.
- **Kiểm tra nhanh không cần Synopsys:** `bash check_all.sh` (cần Verilator 5). Mô phỏng tự kiểm tra và lint `rtl/`, in `TEST PASSED` hoặc `TEST FAILED` cho từng task.
- **Synthesis Cyclone IV:** `bash quartus_synth.sh` (Quartus Lite 23.1, Analysis & Synthesis, chưa cần board).
- **Compile cho DE10-Nano:** `bash de10nano_build.sh`, ra file `.sof`, không nạp board. Cần Quartus Lite có hỗ trợ thiết bị Cyclone V. Lệnh nạp board ghi sẵn trong đầu script, chưa thử.

Chạy script bằng `bash` vì ổ chứa lab có thể không cho chạy trực tiếp file (noexec).

## Nối chân trên DE10-Nano

Board chỉ có 4 SW, 2 KEY, 8 LED và không có LED 7 đoạn. KEY nhấn = 0, SW gạt lên = 1, LED sáng = 1. Chân lấy từ DE10-Nano User Manual (clock V11, SW, KEY, LED, GPIO_0).

| Task | Vào | Ra |
|---|---|---|
| 1 | SW0 = x, SW1 = y, SW2 = s | LED0 = mux (assign), LED1 = mux (always_comb) |
| 2 | SW3..0 = d3..d0, KEY nhấn = s | LED0, LED1 = hai cách làm |
| 3-1 | SW3..0 = số hex | 7 đoạn ra LED6..0 và GPIO_0[6:0] |
| 3-2 | SW3..0 = v | hàng đơn vị ra GPIO_0[6:0] và LED6..0, hàng chục ra GPIO_0[13:7] |
| 4-1 | SW3..0 = a, b cố định 0101, KEY0 nhấn = cin | LED3..0 = s, LED4 = cout |
| 4-3 | SW3..0 = a, b = KEY nhấn (0..3) | LED7..0 = tích |
| 5 | KEY0 = reset | LED3..0 = count, LED7 = xung chậm |
| 6 | SW = a ({SW,SW}), KEY0 = reset | LED7..0 = S, GPIO_0[0] = carry, GPIO_0[1] = overflow |
| 7 | SW0 = w, KEY0 = reset | LED0 = z, LED1 = xung chậm, LED2 = w |

Task 5 đến 7 chạy bằng xung chậm khoảng 1,5 Hz chia từ clock 50 MHz (`clk_slow.sv`). Các chân GPIO_0 chỉ có tác dụng khi gắn thêm LED 7 đoạn ngoài.

## Tài nguyên (compile trên máy tác giả)

| Task | Cyclone IV (LE / thanh ghi) | DE10-Nano (ALM / thanh ghi) |
|---|---|---|
| 1 mux 2-to-1 | 1 / 0 | 1 / 0 |
| 2 mux 4-to-1 | 2 / 0 | 2 / 0 |
| 3-1 hex2led7 | 7 / 0 | 4 / 0 |
| 3-2 bin2dec_2led | 8 / 0 | 5 / 0 |
| 4-1 adder4 (FA chain) | 9 / 0 | 4 / 0 |
| 4-3 mult4x4 (FA) | 26 / 0 | 6 / 0 |
| 5 counter4 | 4 / 4 | 15 / 29 |
| 6 accum8 | 18 / 18 | 19 / 39 |
| 7 fsm_seq | 11 / 8 | 18 / 33 |

Số ở cột DE10-Nano gồm cả wrapper (bộ chia xung ở task 5 đến 7).

## Điểm lệch so với guide

- Guide ghi mã LED số 5 là `7'b110_0111`, đây là lỗi in. Dùng mã đúng `7'b110_1101`.
- Guide không có Task 4-2 (đánh số nhảy từ 4-1 sang 4-3).
- Task 7: sơ đồ trạng thái cho z = 1 ngay sau khi có 4 bit giống nhau liên tiếp, chữ trong guide nói "5 xung". Code làm theo sơ đồ trạng thái.
- Ví dụ `always_comb` của Task 1 trong guide gõ nhầm `m=y:`, đã sửa thành `m=y;`.
- Khối `$fsdbDumpfile/$fsdbDumpvars` chỉ bật khi biên dịch bằng VCS (macro `VCS`); simulator khác ghi `.vcd`.

## Nạp DE10-Nano từ Raspberry Pi (chưa thử trên board thật)

File `.sof` build sẵn nằm trong `taskN_*/fpga_de10nano/de10nano.sof` (9 file). DE10-Nano có sẵn USB-Blaster II trên board (cổng mini-USB đánh dấu "USB-Blaster II"), nối thẳng cổng USB của Pi.

1. Cài openFPGALoader trên Pi (nếu `apt` không có gói thì build từ mã nguồn `github.com/trabucayre/openFPGALoader`):
   ```
   sudo apt install openfpgaloader
   ```
   Chép file luật udev `99-openfpgaloader.rules` của openFPGALoader vào `/etc/udev/rules.d/`, chạy `sudo udevadm control --reload-rules && sudo udevadm trigger`, rút cắm lại cáp USB.
2. Chép file `.sof` từ PC sang Pi (thay `<pi>` bằng tên hoặc IP của Pi):
   ```
   scp "VLSI_LAB/VLSI_LAB_1/task5_counter4/fpga_de10nano/de10nano.sof" pi@<pi>:~/de10/task5.sof
   ```
   Hoặc trên Pi `git pull` repo này rồi dùng file trong đúng đường dẫn trên.
3. Kiểm tra cáp thấy board:
   ```
   openFPGALoader -b de10nano --detect
   ```
4. Nạp vào SRAM của FPGA (mất khi tắt nguồn):
   ```
   openFPGALoader -b de10nano ~/de10/task5.sof
   ```
Chuyển công tắc cấu hình MSEL trên board về chế độ cho phép nạp qua JTAG nếu lệnh báo không cấu hình được; cách đặt MSEL xem manual DE10-Nano, chương 3. Cách khác: `quartus_pgm -c "DE-SoC [1-1]" -m jtag -o "p;de10nano.sof@2"` trên máy có Quartus Programmer (PC x86, không có bản cho Pi).
Cách nối SW, KEY, LED cho từng task xem bảng "Nối chân trên DE10-Nano" ở trên.
