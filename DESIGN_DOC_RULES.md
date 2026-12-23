# DESIGN DOC RULES: tài liệu thiết kế VLSI / FPGA

Version 2 · 2026-12-20 (bản chung, không gắn với board cụ thể)

File này là luật chung, bắt buộc mỗi khi viết tài liệu thiết kế số (design spec, architecture doc, HANDOFF, README)
cho **mọi** project VLSI/ASIC hoặc FPGA, bất kể chip, board hay hãng (Intel, AMD/Xilinx, Lattice, Gowin, ASIC).
Đọc hết file này **trước khi** viết dòng đầu tiên. Các ví dụ cụ thể (dob2bin, Cyclone IV) chỉ để minh họa, không phải phạm vi.

Tài liệu gốc mà file này dựa vào (khi mâu thuẫn thì bản gốc thắng):

| Tài liệu | Vị trí | Dùng cho |
|---|---|---|
| Diagram style rules | `FPGA/templates/diagram_style/DIAGRAM_STYLE_RULES.md` (bản sao: `VLSI_LAB/templates/diagram_style/`) | Mọi sơ đồ: block diagram, clock/reset tree, FSM |
| Generator draw.io mẫu | `FPGA/templates/diagram_style/gen_architecture_template.py` (bản sao cùng chỗ) | Sinh file `.drawio` bằng Python |
| Project mẫu hoàn chỉnh (ví dụ) | `FPGA/projects/dob2bin/` (`HANDOFF.md`, `README.md`, `docs/`) | Cấu trúc tài liệu, cách trình bày, mức chi tiết |
| Template spec do người chấm/khách hàng đưa (nếu có) | vd `VGU_ECE_MEE_VLSI_Design_rtl_design_spec_template.pdf` | Bản nộp chính thức |

---

## 1. Trước khi viết

| # | Rule |
|---|------|
| P1 | Đọc `DIAGRAM_STYLE_RULES.md` và mở các PNG của project mẫu để thấy chuẩn trình bày. Không tự nghĩ ra style khác. |
| P2 | Xác định **target thật** trước khi vẽ: FPGA (part number, package, tài nguyên LUT/LE, block RAM, DSP, PLL, số chân IO, VCCIO) hoặc ASIC (thư viện cell, node, tần số mục tiêu, SRAM macro có hay không). Nguồn: datasheet hãng, schematic board, project đã chạy. Không đoán. |
| P3 | Với board: lập pin map từ schematic (header, chân on-board như clock, nút, LED, bộ nhớ ngoài) và kiểm tra chân nào đã bị linh kiện/module khác chiếm trước khi gán. |
| P4 | Ngân sách tài nguyên (logic, RAM, DSP, chân, diện tích ASIC) tính theo target thật đã xác định ở P2. Số ước lượng ghi rõ "ước lượng" và thay bằng số từ report của tool khi có. |
| P5 | Không bịa khối, linh kiện, chân, buffer clock không tồn tại (rule G12, C3). Thông tin chưa biết ghi vào mục "Các điểm cần review", không điền đại. |

## 2. Định dạng đầu ra

| # | Rule |
|---|------|
| O1 | **Sơ đồ = draw.io** (`.drawio`), mỗi sơ đồ một page, sinh bằng script Python copy từ `gen_architecture_template.py` (giữ các hàm `Page.title`, `Page.legend`, `Page.body_shift`, `blk`, `arrow`, `pin`, `bubble`, `arc`, `table`). Script lưu ở `docs/src/`. |
| O2 | Xuất PNG từng page: `xvfb-run -a drawio -x -f png --scale 1.5 --border 20 --page-index N -o out.png in.drawio --no-sandbox`. |
| O3 | **Không** thay draw.io bằng SVG tự vẽ, mermaid, widget trong Claude Docs, hay ảnh vẽ tay. Những thứ đó chỉ dùng để phác thảo nhanh khi user hỏi, không phải tài liệu thiết kế. |
| O4 | Văn bản = Markdown trong thư mục project: `HANDOFF.md` (đặc tả trước khi code) và `README.md` (sau khi triển khai). Bản nộp môn VLSI làm theo template của thầy (mục 6), nội dung lấy từ HANDOFF. |
| O5 | Viết tiếng Việt, câu đầy đủ, thuật ngữ kỹ thuật giữ tiếng Anh. Số luôn kèm đơn vị. Bảng kiểu TI (rule G10). |

## 3. Bộ sơ đồ bắt buộc

Mỗi project có ít nhất 3 page, đặt trong một file `docs/<project>_architecture.drawio`:

| Page | Tên | Nội dung chính | Rule |
|---|---|---|---|
| 1 | `<PROJECT> - FUNCTIONAL BLOCK DIAGRAM` | Khung chip/top, pin trên viền, các khối Ux, tín hiệu giữa khối | B1–B11 |
| 2 | `<PROJECT> - CLOCK & RESET TREE` | Clock tree + reset tree (mỗi cái một viền nét đứt), bảng clock/reset, timing | C1–C8 |
| 3 | `<PROJECT> - CONTROL FSM (Ux)` | Control FSM chính, bubble tròn, 2 bảng encoding/transition | F1–F9 |

Thiết kế không có control FSM (datapath thuần, tổ hợp) thì page 3 thay bằng sơ đồ datapath hoặc timing chính, ghi lý do trong HANDOFF.

Với thiết kế lớn (CPU, SoC, MCU) thêm các page cùng style:

| Page thêm | Khi nào | Nội dung |
|---|---|---|
| Top-level SoC block diagram | Có bus / nhiều subsystem | Master, interconnect, slave, external memory; mỗi subsystem là một khối Ux |
| Subsystem block diagram | Mỗi subsystem phức tạp (core pipeline, XIP, SDRAM ctrl, debug) | Datapath bên trong, cùng quy tắc B1–B11 |
| Memory map | Có bus địa chỉ | Bảng kiểu TI: vùng, địa chỉ, kích thước, quyền, ghi chú |
| Pin map | Mọi project lên board | Bảng header / chân FPGA / tín hiệu / hướng / ghi chú, khớp `.qsf` |
| Timing diagram | Giao thức bus, SDRAM, SPI, UART frame | Waveform có kích thước chu kỳ |

Tóm tắt rule sơ đồ (chi tiết ở `DIAGRAM_STYLE_RULES.md`):

- Title góc trên phải, xanh `#0000FF`, đậm: `<PROJECT> - <TÊN SƠ ĐỒ>` + `Version N`. Không subtitle, không footer.
- Legend góc trên trái, 2 khung cam nét đứt: Part Definition và Signal Definition, cách sơ đồ ~60 px, mỗi mục một màu riêng.
- Màu khối (FOX-M4): Interface `#DAE8FC`, Datapath `#CCFF99`, Checker `#FFF2CC`, Control `#F8CECC`, Register/storage `#E5CCFF`, Clock `#FFCC99`, Reset `#FFD966`, Other `#E2E2E2`, loại mới `#B8E6E0`. Khối vuông góc, viền đen 1.5 px.
- Màu tín hiệu: data bus xanh dương + bus slash `xN`, control xanh lá, clock tím hồng, clock enable tím nét đứt, reset cam, pin I/O đen, power đỏ.
- Mỗi khối 3 dòng: **Tên chức năng** / `Ux · file.sv` / chức năng ngắn. Refdes khớp HANDOFF.
- Khối theo cột đều, luồng trái sang phải, dây ngang thẳng, rẽ vuông góc trong hành lang. Mọi dây có đích, không dây treo.
- clk/rst_n toàn cục không vẽ tỏa ra ở page 1, chỉ vẽ ở page Clock & Reset.
- Clock tree vẽ đúng tài nguyên clock của target, không buffer tự bịa. Ví dụ: Intel Cyclone `OSC → CLK pin → (PLL) → CLKCTRL → GCLK → khối lá`; AMD/Xilinx `CLK pin → IBUF → (MMCM/PLL) → BUFG → khối lá`; ASIC `clock port → (PLL/clock gen) → CTS tree (do tool sinh, vẽ một khối) → khối lá`.
- FSM: bubble tròn ghi tên/mã/Moore output, mỗi state một màu, mũi tên reset đỏ, self-loop cong tròn, 2 bảng bên phải.
- **Không chữ nào đè lên khối, line hay chữ khác.** Render PNG và soi từng page trước khi giao.

## 4. Cấu trúc HANDOFF.md (đặc tả trước khi code)

Theo đúng thứ tự của `dob2bin/HANDOFF.md`:

1. Header: tên project, **Trạng thái**, **Ngày**, **Rev**, người code tiếp, danh sách tài liệu đi kèm (drawio, PNG, xlsx).
2. `## 1. Mục tiêu`: yêu cầu đánh số, ví dụ input → output cụ thể.
3. `## 2. Phần cứng / Target`: FPGA thì bảng board, part number, clock, I/O voltage, cách nạp, nguồn pinout; ASIC thì thư viện, node, corner, tần số mục tiêu.
4. `## 3. Pin map / Top IO`: FPGA thì bảng header / chân FPGA / signal / dir, chân on-board, cảnh báo điện áp; ASIC thì bảng top IO (signal, width, dir, mô tả).
5. `## 4. Giao thức` (UART, bus, debug...): định dạng, timing, phản hồi, trường hợp lỗi.
6. `## 5. Kiến trúc`: một clock domain hay nhiều, kiểu reset; bảng ID / Module (file) / Chức năng / Port chính; gợi ý tính toán.
7. `## 6. Cấu trúc thư mục cần tạo`: cây thư mục, file constraint mẫu (QSF/XDC/PCF + SDC), mục tiêu 0 Critical Warning.
8. `## 7. Kiểm chứng`: mô phỏng (testbench, task, danh sách case, unit test, reference model) và trên board (từng bước).
9. `## 8. Các điểm cần review (chốt trước khi code)`: câu hỏi đánh số, mỗi câu kết thúc bằng `→ OK?`.
10. `## 9. Rủi ro và lưu ý`.

Với project VLSI/ASIC, mục 7 phải có thêm: checklist tính năng, coverage (line/branch/FSM/toggle + covergroup), SVA (nếu có), lint (vd Spyglass), synthesis (vd Fusion Compiler/Design Compiler: thư viện, clock constraint, báo cáo area/timing/power).

## 5. Cấu trúc README.md (sau khi triển khai)

1. Mô tả 1 đoạn + ví dụ, bảng thông số (board, ngôn ngữ, tool, trạng thái từng phần **đạt / chưa đo**).
2. `## 1. Sơ đồ`: nhúng PNG từng page, pin map, ảnh chụp thật từ tool (RTL/schematic viewer, netlist sau fit, FSM viewer, floorplan) và waveform.
3. `## 2. Cấu trúc thư mục`: cây thư mục, bảng module ID / File / Chức năng, tham số top.
4. `## 3. Kết quả triển khai`: mô phỏng, build/synthesis (tài nguyên, Fmax hoặc slack, warning), gate-level, chạy trên board.
5. `## 4. Cách chạy lại`.

## 6. Bản nộp theo template bên ngoài

Khi người chấm hoặc khách hàng đưa template riêng thì làm theo template đó, nội dung lấy từ HANDOFF và sơ đồ. Ví dụ template spec của môn VLSI Design Lab (VGU) map như sau:

| Phần trong template | Lấy từ |
|---|---|
| Trang bìa: Title, tên, ID, lớp, mm/yyyy | Điền thật, không để placeholder |
| Revision history (Revision, Modified by, Description) | Mỗi lần đổi spec thêm một dòng `v0rN` |
| Table of Contents | Tự sinh |
| Introduction | HANDOFF mục 1 |
| System Block Diagram + mô tả | PNG page 1 (top-level) + đoạn mô tả từng khối |
| Top IO Description: ID, Signal, Bit width, IO, Description | Port của top module, khớp pin map |
| Module_X Design (mỗi khối Ux một chương): functionality, Module IO (Pin Name, Direction, Description), Block Diagram, Design Details (logic circuit, timing diagram, state machine) | Subsystem block diagram, timing page, FSM page, bảng port |
| Review (ID, Reviewed by, Date, Note) | Để trống cho người review |

## 7. Quy ước đặt tên

- Refdes `U0` = top, `U1, U2…` cho từng khối; giữ nguyên số khi thêm khối mới (không đánh lại).
- File RTL: `<module>.sv`, `.v` hoặc `.vhd`; tên module = tên file.
- Tín hiệu active-low có hậu tố `_n`; clock `clk_*`, clock enable `*_tick` hoặc `*_ce`; bus ghi rõ độ rộng `[N-1:0]`.
- Tên chân trên sơ đồ: `TÊN_PIN (PIN_xx)`.

## 8. Lưu trữ

```
<project>/
├── HANDOFF.md, README.md
├── docs/
│   ├── <project>_architecture.drawio     tất cả page
│   ├── <project>_arch_pN_<name>.png      PNG từng page
│   ├── impl/                             ảnh chụp thật từ tool, waveform
│   ├── ref/                              schematic, datasheet
│   └── src/gen_architecture.py           script sinh drawio
```

## 9. Checklist trước khi giao

- [ ] Đã đọc `DIAGRAM_STYLE_RULES.md` và project mẫu `dob2bin`.
- [ ] Target, pin, tài nguyên lấy từ datasheet/schematic/project thật, không đoán.
- [ ] Có đủ page 1–3 (+ page thêm nếu là SoC), file `.drawio` + PNG từng page.
- [ ] Mọi checklist của `DIAGRAM_STYLE_RULES.md` mục 6 đều đạt; đã soi PNG, không chữ đè.
- [ ] HANDOFF đủ 9 mục, có mục "Các điểm cần review".
- [ ] Refdes, tên file, tên tín hiệu khớp nhau giữa sơ đồ, HANDOFF và RTL.
- [ ] Số ước lượng có ghi "ước lượng"; số đo thật có nguồn (report của tool).
- [ ] Có template bên ngoài thì bản nộp theo đúng template đó (mục 6).
