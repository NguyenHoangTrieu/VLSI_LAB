# Nhật ký làm Lab 1 (VLSI SVRTL Lab Guide)

Ngày làm: 2026-12-16. Kết quả cuối: 9 task trong `VLSI_LAB/VLSI_LAB_1`, mô phỏng đạt, synthesis đạt, build DE10-Nano đạt. Chưa nạp board.

## 1. Tạo folder
- Tạo nhầm `VLSI/vlsi lab 1`, sau đó bạn đổi ý: tạo `VLSI/VLSI_LAB/VLSI_LAB_1` và xoá folder cũ.
- Folder cũ chỉ có file `.keep` trống nên xoá không mất gì. Sau xoá, `VLSI` còn `VLSI_LAB` và `VLSI_MNT1`.
- Công cụ chép file của mình không xoá được, nên việc xoá phải đi qua phiên Remote Control.

## 2. Đọc đề
- Đề nằm trong file zip bạn upload (`VLSIDesignL/`, 12 PDF). Dùng `VGU_ECE_MEE_VLSI_Design_SVRTL_LabGuide.pdf` (60 trang), phần Lab 1 (trang 5 đến 32).
- Kết quả: 7 task. Task 1 mux 2-to-1, Task 2 mux 4-to-1, Task 3 giải mã LED 7 đoạn (3-1, 3-2), Task 4 bộ cộng và bộ nhân (4-1, 4-3), Task 5 bộ đếm 4-bit, Task 6 bộ tích luỹ 8-bit, Task 7 FSM nhận chuỗi bit.
- Tách theo từng bài nhỏ thì thành 9 folder: task1, task2, task3_1, task3_2, task4_1, task4_3, task5, task6, task7.
- Đọc cả các hình trong guide (sơ đồ khối Task 3-2, mạch FA, mảng nhân, bộ tích luỹ, sơ đồ trạng thái Task 7) vì chữ trong PDF không đủ.
- Phần FPGA tham khảo: `New Volume/FPGA` có Quartus Lite 23.1 (lúc đó chỉ Cyclone IV), script `bin/fpga`, project mẫu `blink`.

## 3. Viết RTL và testbench
Mỗi task theo cấu trúc guide: `rtl/`, `include/`, `test.sv` (program), `<tên>_test_top.sv`, `run_vcs`.

| Task | RTL | Kiểm tra trong testbench |
|---|---|---|
| 1 mux 2-to-1 | `assign` và `always_comb` | 8 tổ hợp |
| 2 mux 4-to-1 | `case` và `d[s]` | 64 tổ hợp |
| 3-1 hex2led7 | `case` 16 giá trị | 16 giá trị, so với bảng viết độc lập |
| 3-2 bin2dec 2 LED | M1 theo sơ đồ khối (so sánh >9, circuit A, mux), M2 dùng `case` | 16 giá trị cả 2 cách |
| 4-1 bộ cộng 4-bit | FA 1-bit, ripple 4 FA, toán tử `+` | 512 tổ hợp (a, b, cin) |
| 4-3 bộ nhân 4x4 | dùng FA 1-bit và dùng bộ cộng n-bit | 256 tổ hợp, so với `a*b` |
| 5 bộ đếm 4-bit | `always_ff`, reset bất đồng bộ | đếm, quay vòng 15 về 0, reset giữa chu kỳ |
| 6 bộ tích luỹ 8-bit | S = S + A, carry, overflow | trường hợp riêng + 300 vector ngẫu nhiên so với mô hình tham chiếu |
| 7 FSM | Moore A..I theo sơ đồ | chuỗi riêng + 1000 bit ngẫu nhiên so với mô hình đếm độ dài chuỗi |

Testbench tự kiểm tra và in `TEST PASSED` hoặc `TEST FAILED`. Khối `$fsdbDumpfile` chỉ bật khi dùng VCS (macro `VCS`), còn lại ghi `.vcd`.

## 4. Mô phỏng và lint (Verilator, thay cho VCS/Spyglass)
- VCS, Verdi, Spyglass chỉ có trên server trường nên không chạy được ở đây. Dùng Verilator 5.020 (`check_all.sh`) mô phỏng và lint `-Wall` cho `rtl/`.
- Gặp lỗi: Verilator 5.020 không chịu biến có giá trị khởi tạo trong `program` (`int errors = 0`). Sửa bằng cách khai báo rồi gán trong `initial`.
- Gặp lỗi: thư mục build trên ổ mạng báo `Input/output error`. Sửa bằng cách build trong thư mục tạm.
- Cảnh báo lint ban đầu và cách xử lý: `comparator_gt9` dùng chưa hết bit `v[0]` (đổi sang `v > 4'd9`); bộ nhân FA dùng mảng bị báo ghi nhiều nguồn (viết lại bằng vector tách riêng); báo vòng lặp giả `UNOPTFLAT` ở chuỗi nhớ (thêm `lint_off` có chú thích).
- Kết quả cuối: cả 9 bộ test `TEST PASSED`, lint `rtl/` sạch.
- Kiểm tra testbench có bắt được lỗi thật: cố ý sửa sai RTL của từng task (đảo mux, sai mã LED số 5, sai carry của FA, đếm cách 2, sai công thức overflow, sai chuyển trạng thái FSM). Tất cả đều báo `TEST FAILED`. Lần đầu có một lỗi cố ý của FA vô tình tương đương mạch gốc nên test vẫn đạt, sửa lại lỗi cố ý rồi test mới báo lỗi.

## 5. Synthesis bằng Quartus trên máy bạn (Cyclone IV EP4CE6E22C8)
Chạy `quartus_synth.sh`, 14 module, 0 lỗi.

| Module | LE | Thanh ghi |
|---|---|---|
| mux2to1, mux2to1_comb | 1 | 0 |
| mux4to1, mux4to1_idx | 2 | 0 |
| hex2led7 | 7 | 0 |
| bin2dec_2led_m1, m2 | 8 | 0 |
| adder4_fa | 9 | 0 |
| adder4 | 6 | 0 |
| mult4x4_fa | 26 | 0 |
| mult4x4_addn | 30 | 0 |
| counter4 | 4 | 4 |
| accum8 | 18 | 18 |
| fsm_seq | 11 | 8 |

## 6. DE10-Nano (5CSEBA6U23I7)
- Chân lấy từ `DE10-Nano_User_manual.pdf`: clock V11, SW Y24/W24/W21/W20, KEY AH17/AH16, LED W15/AA24/V16/V15/AF26/AE26/Y16/AA23, GPIO_0. Bảng chữ của manual thiếu LED6 và LED7, đối chiếu bằng hình sơ đồ trong manual.
- Mỗi task có `fpga_de10nano/`: `de10nano_top.sv`, `.qsf`, `.qpf`, task 5 đến 7 có thêm `clk_slow.sv` (chia 50 MHz xuống khoảng 1,5 Hz) và `.sdc`. Lint wrapper sạch.
- Lần compile đầu: cả 9 task lỗi `Error (20004)` vì Quartus Lite trên máy chỉ có Cyclone IV.
- Sau khi bạn đồng ý, cài gói chính thức `cyclonev-23.1std.0.991.qdz` (1,34 GB, mã MD5 khớp manifest Intel), chỉ thêm folder `quartus/common/devinfo/cyclonev`, Cyclone IV giữ nguyên. Lưu ý: chạy `qinst.sh` trực tiếp từ đường dẫn có dấu cách lỗi, phải chạy qua symlink.
- Kết quả compile sau khi cài (chỉ compile, không nạp board):

| Task | ALM | Thanh ghi | Chân |
|---|---|---|---|
| 1 | 1 | 0 | 11 |
| 2 | 2 | 0 | 14 |
| 3-1 | 4 | 0 | 19 |
| 3-2 | 5 | 0 | 26 |
| 4-1 | 4 | 0 | 13 |
| 4-3 | 6 | 0 | 14 |
| 5 | 15 | 29 | 10 |
| 6 | 19 | 39 | 16 |
| 7 | 18 | 33 | 11 |

## 7. Điểm lệch so với guide
- Guide ghi mã LED số 5 là `7'b110_0111`, đây là lỗi in. Dùng mã đúng `7'b110_1101`.
- Guide không có Task 4-2 (đánh số nhảy từ 4-1 sang 4-3).
- Task 7: sơ đồ trạng thái cho z = 1 ngay sau khi có 4 bit giống nhau liên tiếp, còn chữ trong guide nói "5 xung". Code làm theo sơ đồ trạng thái.
- Guide có lỗi gõ `m=y:` trong ví dụ `always_comb` của Task 1, đã sửa thành `m=y;`.
- Guide mô tả Task 4-1 là bộ cộng 4-bit nhưng hình là FA 1-bit; làm cả FA 1-bit và bộ cộng 4-bit (có cin).

## 8. Chưa làm hoặc còn lại
- Chưa chạy VCS, Verdi, Spyglass (chỉ có trên server trường). Các file `run_vcs` viết theo guide nhưng chưa chạy thử.
- Chưa nạp board, chưa thử trên board thật. Lệnh nạp ghi trong đầu `de10nano_build.sh`.
- Task 3 cần gắn LED 7 đoạn ngoài vào GPIO_0 (board không có LED 7 đoạn). Task 4-1 để b cố định, Task 4-3 lấy b từ 2 KEY.
- File thừa có thể xoá: `.keep`, `README.md.bak` trong `VLSI_LAB_1`.
- Cảnh báo cũ: dòng chú thích đầu `de10nano_build.sh` vẫn ghi "mới có Cyclone IV".
