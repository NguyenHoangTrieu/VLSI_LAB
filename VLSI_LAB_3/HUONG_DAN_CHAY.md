# Hướng dẫn chạy Lab 3: VCS, Verdi, SpyGlass, Quartus và nạp FPGA

Ngày 2026-12-30. Mô tả thiết kế và tập lệnh nằm ở [README.md](README.md).

| Việc | Chạy ở đâu | Cách làm | Mục |
|---|---|---|---|
| Mô phỏng VCS | Server Synopsys của trường | Lệnh | 2 |
| Xem waveform bằng Verdi | Server | Giao diện | 3 |
| Lint bằng SpyGlass | Server | Giao diện hoặc lệnh | 4 |
| Chép kết quả vào bài nộp | Server, rồi máy cá nhân | Lệnh | 5 |
| Build Quartus cho EP4CE6 | Máy cá nhân | Giao diện hoặc lệnh | 6 |
| Nạp board | Máy cá nhân | Lệnh (J-Link) hoặc giao diện (USB-Blaster) | 7 |
| Thử trên board | Board EP4CE6 | Bấm nút, xem UART | 8 |

**Phần nào đã chạy thử:**

- Đã chạy ngày 2026-12-30: build Quartus bằng lệnh (0 error, 0 Critical Warning, timing đạt) và đổi `.sof` sang `.rbf`.
- Lệnh SpyGlass ở mục 4.2 dùng cùng trình tự goal đã chạy được cho Lab 1 trên server (bản W-2024.09-SP2-7), chưa chạy cho Lab 3.
- Chưa chạy: VCS của Lab 3 trên server và nạp Lab 3 lên board.
- Tên menu trong các bước giao diện có thể khác một chút tùy phiên bản.

## 1. Chuẩn bị server

1. Bật FortiClient VPN.
2. Trên máy cá nhân, chép code lên server:

```bash
cd "/run/media/nguyenhoangtrieu/New Volume/VLSI/VLSI_LAB"
scp -r VLSI_LAB_3 submission_lab3 vgustd.21726006@172.16.2.89:~/Documents/VLSIDesign/labs/VLSI_LAB/
```

3. Đăng nhập server bằng X2Go (cần giao diện đồ họa cho Verdi và SpyGlass), rồi mở terminal.
4. Kiểm tra môi trường, cả bốn lệnh phải in ra đường dẫn:

```bash
which vcs verdi spyglass sg_shell
```

Thiếu lệnh nào thì môi trường Synopsys chưa được nạp trong terminal đó.

## 2. Mô phỏng bằng VCS

### Task 1

```bash
cd ~/Documents/VLSIDesign/labs/VLSI_LAB/VLSI_LAB_3/task1_simple_proc
```

Compile:

```bash
vcs -full64 -sverilog -lca -debug_access+all -kdb -timescale=1ns/100ps -l comp.log \
    ./rtl/proc_ctrl.sv ./rtl/proc_datapath.sv ./rtl/simple_proc.sv \
    ./test.sv ./simple_proc_test_top.sv
```

Chạy mô phỏng:

```bash
./simv -l sim.log
```

### Task 2

```bash
cd ~/Documents/VLSIDesign/labs/VLSI_LAB/VLSI_LAB_3/task2_proc_ext
```

```bash
vcs -full64 -sverilog -lca -debug_access+all -kdb -timescale=1ns/100ps -l comp.log \
    ./rtl/proc_ctrl.sv ./rtl/proc_datapath.sv ./rtl/simple_proc.sv \
    ./rtl/addr_counter.sv ./rtl/inst_mem.sv ./rtl/proc_ext.sv \
    ./test.sv ./proc_ext_test_top.sv
```

```bash
./simv -l sim.log
```

File `run_vcs` trong mỗi task chứa đúng hai lệnh trên, gõ `bash run_vcs` là chạy cả hai.

### Kiểm tra kết quả

```bash
grep -E "TEST PASSED|TEST FAILED|ERROR" sim.log
```

- Đạt: có dòng `TEST PASSED` và không có `ERROR`.
- `vcs` lỗi: tìm chữ `Error` đầu tiên trong `comp.log`.
- Mô phỏng tạo ra file waveform `simple_proc.fsdb` (Task 1) hoặc `proc_ext.fsdb` (Task 2).

| Option | Ý nghĩa |
|---|---|
| `-full64` | Chạy bản 64 bit |
| `-sverilog` | Đọc cú pháp SystemVerilog |
| `-lca` | Cho phép dùng các tính năng LCA (limited customer availability) |
| `-debug_access+all`, `-kdb` | Giữ thông tin debug và tạo database cho Verdi |
| `-timescale=1ns/100ps` | Đơn vị thời gian 1 ns, độ phân giải 100 ps |
| `-l comp.log` | Ghi log ra file |

## 3. Xem waveform bằng Verdi

Chạy trong thư mục của task, sau khi đã mô phỏng:

```bash
verdi -ssf simple_proc.fsdb &
```

Với Task 2:

```bash
verdi -ssf proc_ext.fsdb &
```

1. Trong cửa sổ waveform (nWave), bấm phím `G` hoặc chọn **Signal > Get Signals**.
2. Chọn `simple_proc_test_top` (Task 1) hoặc `proc_ext_test_top` (Task 2) ở cây bên trái, chọn tín hiệu rồi bấm **OK**.
3. Phóng to vào khoảng thời gian trong bảng.
4. Chụp màn hình, lưu thành `task1_simple_proc.png` hoặc `task2_proc_ext.png`.

| Task | Khoảng xem | Tín hiệu |
|---|---|---|
| 1 | 0 đến 560 ns | `clk_s`, `rst_n_s`, `run_s`, `din_s`, `done_s`, `buswires_s`, `regs_s`; trong `DUT/u_ctrl`: `state`, `select` |
| 2 | 0 đến 610 ns | `mclock_s`, `pclock_s`, `resetn_s`, `run_s`, `addr_s`, `din_s`, `done_s`, `buswires_s`, `regs_s` |

Cần thấy trên waveform:

- `mv` và `mvt` mất 2 clock: `T0`, `T1`.
- `add` và `sub` mất 4 clock: `T0`, `T1`, `T2`, `T3`.
- `done = 1` ở clock cuối của lệnh, thanh ghi đích đổi giá trị ở cạnh clock ngay sau đó.

## 4. Lint bằng SpyGlass

Chỉ đọc file trong `rtl/`, không thêm `test.sv` và `*_test_top.sv`. Top của Task 1 là `simple_proc`, của Task 2 là `proc_ext`.

### 4.1. Bằng giao diện

Trong thư mục của task:

```bash
spyglass &
```

1. **File > New Project**, đặt tên `spyglass-1`.
2. **Add File(s)**: chọn tất cả file `.sv` trong `rtl/`.
3. Trong **Set Read Options**, bật SystemVerilog (`enableSV` = yes).
4. **Read Design**, bấm **Run Read Design**. Không được có Fatal hoặc Error.
5. **Goal Setup & Run**: đánh dấu `lint/lint_rtl`.
6. Bấm **Run Goal(s)**.
7. **Analyze Results**: bấm vào từng message để xem dòng RTL tương ứng.

### 4.2. Bằng lệnh

Trong thư mục của task, mở shell và ghi log luôn:

```bash
sg_shell | tee spyglass.log
```

Dán vào dấu nhắc `sg_shell`. Task 1:

```tcl
new_project spyglass-1 -force
read_file -type verilog {rtl/proc_ctrl.sv rtl/proc_datapath.sv rtl/simple_proc.sv}
current_goal Design_Read -alltop
set_option enableSV yes
link_design -force
current_goal lint/lint_rtl -alltop
run_goal
exit -force
```

Task 2 giống hệt, chỉ thay dòng `read_file`:

```tcl
read_file -type verilog {rtl/proc_ctrl.sv rtl/proc_datapath.sv rtl/simple_proc.sv rtl/addr_counter.sv rtl/inst_mem.sv rtl/proc_ext.sv}
```

`new_project ... -force` ghi đè project `spyglass-1` cũ trong thư mục đó.

### 4.3. Kiểm tra kết quả

```bash
grep "Reported Messages" spyglass.log
less spyglass-1/lint/lint_rtl/spyglass_reports/moresimple.rpt
```

Mục tiêu là 0 Fatal và 0 Error. Nếu có Warning, đọc từng dòng để sửa hoặc ghi lý do giữ lại. Các dòng Info như `DetectTopDesignUnits` và `ElabSummary` là bình thường.

## 5. Chép kết quả vào bài nộp

Trên server. Task 1:

```bash
cd ~/Documents/VLSIDesign/labs/VLSI_LAB
mkdir -p submission_lab3/{SimulationLog_Waveform,SpyglassResult}/{task1_simple_proc,task2_proc_ext}
cp VLSI_LAB_3/task1_simple_proc/{comp.log,sim.log} submission_lab3/SimulationLog_Waveform/task1_simple_proc/
cp VLSI_LAB_3/task1_simple_proc/spyglass-1/lint/lint_rtl/spyglass_reports/moresimple.rpt submission_lab3/SpyglassResult/task1_simple_proc/
```

Task 2:

```bash
cp VLSI_LAB_3/task2_proc_ext/{comp.log,sim.log} submission_lab3/SimulationLog_Waveform/task2_proc_ext/
cp VLSI_LAB_3/task2_proc_ext/spyglass-1/lint/lint_rtl/spyglass_reports/moresimple.rpt submission_lab3/SpyglassResult/task2_proc_ext/
```

Nếu chạy SpyGlass bằng lệnh (mục 4.2), chép thêm `spyglass.log` vào cùng chỗ với `moresimple.rpt`. Chép ảnh waveform vào `submission_lab3/SimulationLog_Waveform/`.

Lấy về máy cá nhân, chạy trên máy cá nhân:

```bash
cd "/run/media/nguyenhoangtrieu/New Volume/VLSI/VLSI_LAB"
scp -r vgustd.21726006@172.16.2.89:~/Documents/VLSIDesign/labs/VLSI_LAB/submission_lab3/SimulationLog_Waveform submission_lab3/
scp -r vgustd.21726006@172.16.2.89:~/Documents/VLSIDesign/labs/VLSI_LAB/submission_lab3/SpyglassResult submission_lab3/
```

## 6. Build Quartus cho EP4CE6E22C8 (Task 2)

Từ mục này trở đi chạy trên máy cá nhân. Project: `task2_proc_ext/fpga_ep4ce6`, revision `ep4ce6`.

```bash
cd "/run/media/nguyenhoangtrieu/New Volume/VLSI/VLSI_LAB/VLSI_LAB_3/task2_proc_ext/fpga_ep4ce6"
```

### 6.1. Bằng giao diện

```bash
~/fpga_ssd/intelFPGA_lite/23.1std/quartus/bin/quartus --64bit ep4ce6.qpf &
```

1. Nếu project chưa mở: **File > Open Project**, chọn `ep4ce6.qpf` (không dùng **File > Open**).
2. **Assignments > Device**: kiểm tra device là `EP4CE6E22C8`.
3. **Assignments > Pin Planner**: đối chiếu chân với bảng ở mục 8.
4. **Processing > Start Compilation** (`Ctrl+L`).
5. Khi xong, xem **Compilation Report**: Flow Summary (tài nguyên) và Timing Analyzer (slack).
6. Đổi sang `.rbf` nếu nạp bằng J-Link: **File > Convert Programming Files**, chọn **Programming file type** là `Raw Binary File (.rbf)`, đặt tên `output_files/ep4ce6_jtag.rbf`, **Add File** chọn `output_files/ep4ce6.sof`, bấm **Generate**. Không bật Compression. Làm bằng lệnh ở 6.2 nhanh hơn.

### 6.2. Bằng lệnh

Build:

```bash
~/fpga_ssd/intelFPGA_lite/23.1std/quartus/bin/quartus_sh --flow compile ep4ce6
```

Đổi `.sof` sang `.rbf` không nén:

```bash
~/fpga_ssd/intelFPGA_lite/23.1std/quartus/bin/quartus_cpf -c output_files/ep4ce6.sof output_files/ep4ce6_jtag.rbf
```

Kiểm tra dung lượng, phải khoảng 368 KB:

```bash
ls -l output_files/ep4ce6_jtag.rbf
```

Mỗi lần build lại phải chạy lại lệnh `quartus_cpf`, nếu không sẽ nạp nhầm bản cũ.

### 6.3. Kết quả để đối chiếu

```bash
cat output_files/ep4ce6.fit.summary output_files/ep4ce6.sta.summary
```

| Mục | Giá trị ngày 2026-12-30 |
|---|---|
| Logic elements | 495 / 6.272 (8 %) |
| Registers | 365 |
| Pins | 7 / 92 |
| Setup slack xấu nhất, `clk_50m` | 13,918 ns |
| Hold slack xấu nhất, `clk_50m` | 0,187 ns |

Slack âm là không đạt timing. Các warning 18236, 292013, 15714 và 169177 đã có trong lần build này và không chặn việc nạp thử.

## 7. Nạp board

| Cách nạp | Tắt nguồn | Ghi chú |
|---|---|---|
| SRAM (7.1) | Mất | Nên dùng để thử, không đụng tới flash |
| Flash cấu hình (7.2) | Còn | **Ghi đè bản VRV_MCU build 11** đang nằm trong flash theo tài liệu VRV_MCU |

### 7.1. SRAM bằng J-Link

Quartus Programmer không nhận J-Link nên phải dùng openFPGALoader.

1. Cắm J-Link vào JTAG của board và vào máy tính, cấp nguồn cho board.
2. Kiểm tra máy đã thấy J-Link, phải có một dòng `1366:0105`:

```bash
lsusb | grep 1366
```

3. Đưa openFPGALoader vào PATH của terminal đang mở:

```bash
. ~/fpga_ssd/env.sh
```

4. Kiểm tra JTAG, phải thấy idcode `0x20f10dd` (có thể in kèm số 0 ở đầu):

```bash
openFPGALoader -c jlink --detect
```

5. Nạp, chạy trong thư mục `fpga_ep4ce6`:

```bash
openFPGALoader -c jlink output_files/ep4ce6_jtag.rbf
```

### 7.2. Flash cấu hình bằng J-Link (chỉ khi muốn giữ sau khi tắt nguồn)

Sao lưu flash trước:

```bash
openFPGALoader -c jlink --fpga-part ep4ce622 --dump-flash --file-size 2097152 ~/flash_truoc_lab3.bin
```

Ghi và kiểm tra lại:

```bash
openFPGALoader -c jlink --fpga-part ep4ce622 --verify -f output_files/ep4ce6_jtag.rbf
```

Tắt rồi bật nguồn board để chạy từ flash.

Trả lại VRV_MCU build 11:

```bash
openFPGALoader -c jlink --fpga-part ep4ce622 --verify -f "/run/media/nguyenhoangtrieu/New Volume/VLSI/VRV_MCU/fpga/vrv_mcu.rbf"
```

Dùng file `.rbf` này để trả lại, không ghi thẳng file `.bin` sao lưu: các bản sao lưu trước đây được ghi nhận là có thứ tự bit đảo so với `.rbf`.

### 7.3. Bằng giao diện (chỉ khi có USB-Blaster)

1. Cắm USB-Blaster vào JTAG của board, cấp nguồn.
2. Trong Quartus: **Tools > Programmer**.
3. **Hardware Setup**: chọn `USB-Blaster`. **Mode**: `JTAG`.
4. **Add File**: chọn `output_files/ep4ce6.sof`, đánh dấu **Program/Configure**.
5. Bấm **Start**, chờ thanh tiến trình đạt 100 %.

Cách bằng lệnh tương đương:

```bash
~/fpga_ssd/intelFPGA_lite/23.1std/quartus/bin/quartus_pgm -m jtag -o "p;output_files/ep4ce6.sof"
```

Cách này nạp vào SRAM, tắt nguồn là mất.

## 8. Thử trên board

| Tín hiệu | Chân | Trên board |
|---|---|---|
| `clk_50m` | 23 | Thạch anh 50 MHz |
| `rst_btn_n` | 88 | Nút RESET |
| `key1_n` | 24 | KEY1 = `mclock`, lấy lệnh kế tiếp |
| `key2_n` | 25 | KEY2 = `pclock`, một clock của bộ xử lý |
| `led_n[0]` | 98 | LED1 sáng = `done` |
| `led_n[1]` | 87 | LED2 sáng = `bus[0]` |
| `uart_tx` | 112 | Header P1, nối vào RXD của USB-UART |

1. Nối `uart_tx` vào RXD của USB-UART và nối chung GND. USB-UART phải dùng mức 3,3 V.
2. Mở UART 115200 8N1 (đổi `ttyUSB0` cho đúng máy; thoát bằng `Ctrl+A` rồi `Ctrl+X`):

```bash
picocom -b 115200 /dev/ttyUSB0
```

3. Nhấn RESET.
4. Nhấn KEY1 một lần để lấy lệnh.
5. Nhấn KEY2: 1 lần với `mv`/`mvt`, 3 lần với `add`/`sub`. LED1 sáng và UART in `địa_chỉ kết_quả` (hex).
6. Nhấn KEY2 thêm 1 lần để ghi kết quả vào thanh ghi, LED1 tắt. Quay lại bước 4.

Nhấn từng nút một, giữ rồi thả dứt khoát (debounce khoảng 21 ms).

| Địa chỉ | Lệnh | Số lần KEY2 tới khi LED1 sáng | UART |
|---|---|---|---|
| 0 | `mv r0,#5` | 1 | `00 0005` |
| 1 | `mv r1,#-3` | 1 | `01 FFFD` |
| 2 | `add r0,r1` | 3 | `02 0002` |
| 3 | `mvt r2,#12h` | 1 | `03 1200` |
| 4 | `add r2,#34h` | 3 | `04 1234` |
| 5 | `mv r3,r2` | 1 | `05 1234` |
| 6 | `sub r3,r0` | 3 | `06 1232` |
| 7 | `sub r3,#32h` | 3 | `07 1200` |
| 8 | `mv r4,#255` | 1 | `08 00FF` |
| 9 | `add r4,#1` | 3 | `09 0100` |
| 10 | `mvt r5,#80h` | 1 | `0A 8000` |
| 11 | `sub r5,#1` | 3 | `0B 7FFF` |
| 12 | `mv r6,r5` | 1 | `0C 7FFF` |
| 13 | `add r6,r6` | 3 | `0D FFFE` |
| 14 | `mv r7,#-1` | 1 | `0E FFFF` |
| 15 | `sub r7,r7` | 3 | `0F 0000` |

Địa chỉ 16 đến 31 chứa `mv r0,r0` (kết quả `0002`), sau đó bộ đếm quay về 0.

## 9. Lỗi thường gặp

| Hiện tượng | Cách xử lý |
|---|---|
| `vcs: command not found` | Môi trường Synopsys chưa được nạp, hoặc đang ở máy cá nhân thay vì server |
| Verdi hoặc SpyGlass báo không mở được display | Đăng nhập bằng X2Go, không dùng SSH thường |
| Verdi không có tín hiệu | Chưa chạy `./simv`, hoặc đang đứng sai thư mục |
| SpyGlass báo lỗi cú pháp ở `logic`, `always_ff` | Chưa bật `enableSV` |
| Quartus báo không tìm thấy project | Chưa `cd` vào `fpga_ep4ce6` |
| `openFPGALoader: command not found` | Chạy lại `. ~/fpga_ssd/env.sh` trong terminal đó |
| `lsusb` không có `1366:0105` | Kiểm tra cáp và cổng USB của J-Link |
| Thấy J-Link nhưng không thấy idcode | Kiểm tra nguồn board và chiều cáp JTAG |
| Nạp SRAM lỗi | Kiểm tra `.rbf` khoảng 368 KB (không nén), rồi chạy lại `quartus_cpf` |
| UART không có chữ | Kiểm tra PIN_112 vào RXD, GND chung, 115200 8N1, và đã bấm đủ số lần KEY2 |
| `Permission denied` ở `/dev/ttyUSB0` | Tài khoản phải thuộc nhóm `dialout` |
