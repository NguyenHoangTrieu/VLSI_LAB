# VLSI Lab 2 - RAM và FIFO đồng bộ (SystemVerilog RTL)

Theo `VGU_ECE_MEE_VLSI_Design_SVRTL_LabGuide.pdf`, trang 34-49.

| Folder | Nội dung | Top |
|---|---|---|
| `task1_mem` | RAM 8x8 bit dùng khối DesignWare `DW_ram_r_w_2c_dff`, dữ liệu test lấy từ bảng tính | `DW_ram_r_w_2c` |
| `task2_fifo` | FIFO đồng bộ 8 ô x 8 bit: `fifo_ctrl` (con trỏ, bộ đếm, cờ) + RAM của Task 1 | `lab2_fifo` |

`sim_model/` là mô hình RAM tự viết, chỉ để chạy thử bằng Verilator khi không có DesignWare. Không nộp folder này; trên server VCS dùng mô hình thật của Synopsys.

## Cách chạy

- **Server Synopsys:** trong từng task, `bash run_vcs`, rồi `verdi -ssf mem.fsdb` hoặc `verdi -ssf lab2_fifo.fsdb`. Nếu DesignWare nằm chỗ khác: `DW_SIM=/duong/dan/dw/sim_ver bash run_vcs`.
- **Nộp bài:** folder `submission_lab2` có script chạy VCS và Spyglass cho cả hai task.
- **Kiểm tra nhanh:** `bash check_all.sh` (cần Verilator 5).

## Bài tập bảng tính (Task 1)

Sửa `testdata/mem_test_data.xlsx` hoặc `.csv` (W/R: 1 = ghi, 0 = đọc; Data khi đọc là giá trị mong đợi), rồi sinh lại `include/mem_test_cases.sv`:

    python3 scripts/gen_mem_test.py testdata/mem_test_data.xlsx
    perl    scripts/gen_mem_test.pl testdata/mem_test_data.csv

Hai script cho kết quả giống nhau. Bản Perl chỉ đọc `.csv`. `check_all.sh` luôn sinh lại từ `.csv`, nên nếu sửa `.xlsx` thì xuất lại `.csv`.

## Khác với code mẫu trong guide

- Tiêu đề Task 1 ghi `DW_ram_2r_2w_s_dff` (2 cổng đọc, 2 cổng ghi), nhưng code mẫu dùng `DW_ram_r_w_2c_dff` (1 đọc, 1 ghi). Bài làm theo code mẫu.
- Thêm ngõ ra `data_r_a` (báo dữ liệu đọc đã có) để testbench không phải đoán độ trễ.
- FIFO mẫu báo `full` khi mới có 7 ô, vì bộ đếm chỉ có 3 bit. Ở đây bộ đếm 4 bit, `full` khi đủ 8 ô.
- FIFO mẫu vẫn tăng con trỏ khi ghi lúc đầy hoặc đọc lúc rỗng, và đếm sai khi ghi và đọc cùng lúc. Ở đây yêu cầu không hợp lệ bị bỏ qua, ghi và đọc cùng lúc thì số ô giữ nguyên.
- `mem_mode 5` được hiểu là có thanh ghi ở ngõ vào ghi, nên dữ liệu vào RAM trễ một xung. `fifo_empty` vì vậy xuống 0 sau lần ghi đầu tiên hai cạnh clock, để không đọc nhầm dữ liệu cũ. Ý nghĩa này chưa đối chiếu được với datasheet (cần tài khoản Synopsys); FIFO vẫn chạy đúng với `mem_mode` 1, 3, 5, 7 trên mô hình tự viết.
