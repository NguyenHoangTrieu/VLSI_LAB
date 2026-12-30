# VLSI Lab 3 - Bộ xử lý đơn giản 16 bit (SystemVerilog RTL)

Theo `VGU_ECE_MEE_VLSI_Design_SVRTL_LabGuide.pdf`, trang 50-55.

| Folder | Nội dung | Top |
|---|---|---|
| `task1_simple_proc` | Bộ xử lý: `proc_ctrl` (FSM T0-T3) + `proc_datapath` (IR, r0-r7, A, G, bộ cộng/trừ, mux bus) | `simple_proc` |
| `task2_proc_ext` | Phần mở rộng (optional): bộ đếm địa chỉ + bộ nhớ lệnh 32 x 16 bit + bộ xử lý | `proc_ext` |

## Tập lệnh

| Lệnh | Mã | Kết quả | Số clock |
|---|---|---|---|
| `mv rX,rY` | `0000 XXX 000000 YYY` | rX = rY | 2 |
| `mv rX,#D` | `0001 XXX DDDDDDDDD` | rX = D (9 bit, mở rộng dấu) | 2 |
| `mvt rX,#D` | `0011 XXX DDDDDDDDD` | rX = {D[7:0], 8'h00} | 2 |
| `add rX,rY` / `add rX,#D` | `0100` / `0101` | rX = rX + Op2 | 4 |
| `sub rX,rY` / `sub rX,#D` | `0110` / `0111` | rX = rX - Op2 | 4 |

Lệnh được lấy từ `din` ở T0 khi `run = 1`. `done = 1` ở clock cuối của lệnh; rX có giá trị mới sau cạnh clock kết thúc `done`.

## Chỗ đề không rõ và cách đã chọn

- **mvt:** đề mâu thuẫn. Bảng lệnh ghi rX[15:8] = D[7:0], phần chữ bên dưới ghi rX = {8'h00, D[7:0]}. Bài làm theo bảng, vì ghi theo phần chữ thì mvt chỉ còn là `mv` với số dương. Nếu thầy muốn theo phần chữ: trong `proc_datapath.sv` (cả hai task) đổi `{ir[7:0], 8'h00}` thành `{8'h00, ir[7:0]}`, trong `task1_simple_proc/test.sv` bỏ `* 256` và sửa giá trị mong đợi của các dòng `mvt` cùng các dòng tính tiếp từ chúng, tương tự với bảng trong `task2_proc_ext/test.sv`.
- **add/sub với #D:** đề ghi `D[7:0]`, nhưng mã lệnh có 9 bit D. Bài làm mở rộng dấu 9 bit giống `mv`. Với D từ 0 đến 255 hai cách cho cùng kết quả.
- **Mã không định nghĩa** (`0010`, `1xxx`): kết thúc sau 2 clock, không ghi thanh ghi nào.
- **Ngõ ra thêm `buswires[15:0]`:** không có trong hình top_io. Nếu chỉ có `done` thì không kết quả nào ra khỏi chip và công cụ tổng hợp sẽ xóa hết các thanh ghi.
- **Task 2:** hai clock riêng như hình trong đề. Mỗi xung `mclock` đưa lệnh kế tiếp vào `din`, sau đó `pclock` chạy lệnh. Không cho hai clock lên cùng lúc.

## Chạy bằng tay trên server Synopsys

Từ máy bạn (đã bật VPN), trong thư mục `VLSI_LAB`:

```
scp -r VLSI_LAB_3 vgustd.21726006@172.16.2.89:~/Documents/VLSIDesign/labs/VLSI_LAB/
```

### 1. VCS

Trên server, vào từng task (`run_vcs` là file lệnh theo Step 5 của guide, chỉ chứa lệnh `vcs` và `./simv`):

```
cd ~/Documents/VLSIDesign/labs/VLSI_LAB/VLSI_LAB_3/task1_simple_proc
chmod +x run_vcs
./run_vcs
```

Hoặc gõ thẳng hai lệnh. Task 1:

```
vcs -full64 -sverilog -lca -debug_access+all -kdb -timescale=1ns/100ps -l comp.log \
    ./rtl/proc_ctrl.sv ./rtl/proc_datapath.sv ./rtl/simple_proc.sv \
    ./test.sv ./simple_proc_test_top.sv
./simv -l sim.log
```

Task 2 (`cd ../task2_proc_ext`):

```
vcs -full64 -sverilog -lca -debug_access+all -kdb -timescale=1ns/100ps -l comp.log \
    ./rtl/proc_ctrl.sv ./rtl/proc_datapath.sv ./rtl/simple_proc.sv \
    ./rtl/addr_counter.sv ./rtl/inst_mem.sv ./rtl/proc_ext.sv \
    ./test.sv ./proc_ext_test_top.sv
./simv -l sim.log
```

Cuối `sim.log` phải có `TEST PASSED`.

### 2. Verdi

```
verdi -ssf simple_proc.fsdb &      # task 1
verdi -ssf proc_ext.fsdb &         # task 2
```

Bấm `G` để mở Get Signals, thêm tín hiệu rồi phóng vào đoạn đầu:

- Task 1, 0-560 ns: `clk_s`, `rst_n_s`, `run_s`, `din_s`, `done_s`, `buswires_s`, `regs_s`, và `state`, `select` trong `DUT/u_ctrl`.
- Task 2, 0-610 ns: `mclock_s`, `pclock_s`, `resetn_s`, `run_s`, `addr_s`, `din_s`, `done_s`, `buswires_s`, `regs_s`.

### 3. Spyglass

Theo Step 8 của guide: gõ `spyglass`, Add File các file trong `rtl/` (không thêm testbench), bật SystemVerilog, Read Design, Goal Setup chọn `lint/lint_rtl`, rồi Run Goals. Cách gõ lệnh thay cho giao diện, chạy `sg_shell` trong thư mục task rồi nhập:

```
new_project spyglass-1 -force
read_file -type verilog [glob rtl/*.sv]
current_goal Design_Read -alltop
set_option enableSV yes
link_design -force
current_goal lint/lint_rtl -alltop
run_goal
exit -force
```

### 4. Chép kết quả vào bài nộp

Với từng task, chép `comp.log`, `sim.log` và ảnh waveform vào `submission_lab3/SimulationLog_Waveform/`, kết quả Spyglass vào `submission_lab3/SpyglassResult/`. `RTL/` và `testbench/` đã có sẵn.

## FPGA: board EP4CE6E22C8 (Task 2)

Project ở `task2_proc_ext/fpga_ep4ce6`. Mở `ep4ce6.qpf` bằng Quartus rồi bấm Start Compilation, hoặc gõ:

```
cd task2_proc_ext/fpga_ep4ce6
"/run/media/nguyenhoangtrieu/New Volume/FPGA/intelFPGA_lite/23.1std/quartus/bin/quartus_sh" --flow compile ep4ce6
```

Kết quả: `output_files/ep4ce6.sof`. Nạp bằng J-Link thì đổi sang `.rbf` không nén rồi dùng openFPGALoader (Quartus Programmer không nhận J-Link):

```
~/fpga_ssd/intelFPGA_lite/23.1std/quartus/bin/quartus_cpf -c output_files/ep4ce6.sof output_files/ep4ce6_jtag.rbf
. ~/fpga_ssd/env.sh
openFPGALoader -c jlink --detect
openFPGALoader -c jlink output_files/ep4ce6_jtag.rbf
```

Lệnh cuối nạp vào SRAM, tắt nguồn là mất. File `ep4ce6_jtag.rbf` phải khoảng 368 KB.

| Tín hiệu | Chân | Trên board |
|---|---|---|
| `clk_50m` | 23 | thạch anh 50 MHz |
| `rst_btn_n` | 88 | nút RESET |
| `key1_n` | 24 | KEY1 = mclock, lấy lệnh kế tiếp |
| `key2_n` | 25 | KEY2 = pclock, một clock xử lý |
| `led_n[0]` | 98 | LED1 sáng = `done` |
| `led_n[1]` | 87 | LED2 sáng = bus[0] |
| `uart_tx` | 112 | header P1, nối vào RXD của USB-UART, 115200 8N1 |

Board chỉ có 2 LED nên kết quả 16 bit được gửi ra UART mỗi khi một lệnh xong, dạng `địa_chỉ kết_quả` (hex). `run` luôn bằng 1.

1. Nhấn RESET.
2. Nhấn KEY1 một lần để lấy lệnh.
3. Nhấn KEY2: 1 lần với mv/mvt, 3 lần với add/sub thì LED1 sáng và UART in kết quả.
4. Nhấn KEY2 thêm 1 lần để ghi vào rX (LED1 tắt), rồi quay lại bước 2.

Kết quả đúng của 16 lệnh đầu: `00 0005`, `01 FFFD`, `02 0002`, `03 1200`, `04 1234`, `05 1234`, `06 1232`, `07 1200`, `08 00FF`, `09 0100`, `0A 8000`, `0B 7FFF`, `0C 7FFF`, `0D FFFE`, `0E FFFF`, `0F 0000`.

## FPGA: DE10-Nano (Task 2)

Project ở `task2_proc_ext/fpga_de10nano`, biên dịch như trên với tên project `de10nano`. Task 1 không có project riêng vì các board này không đủ công tắc cho 16 bit `din`.

SW0 = resetn (gạt xuống là reset), SW1 = run, KEY0 = mclock, KEY1 = pclock. LED: SW3..2 = 00 là bus[7:0], 01 là bus[15:8], 10 hoặc 11 là {done, 00, địa chỉ}. Trình tự bấm giống board EP4CE6.
