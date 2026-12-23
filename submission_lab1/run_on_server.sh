#!/bin/bash
# Chạy trên server Synopsys của trường, từ trong folder submission_lab1:
#   bash run_on_server.sh              # tất cả task
#   bash run_on_server.sh task1_mux2to1
# Lấy code từ RTL/ và testbench/, ghi log vào SimulationLog_Waveform/ và SpyglassResult/.
# File tạm (simv, fsdb, project Spyglass) nằm trong work/, không nộp folder này.
cd "$(dirname "$0")" || exit 1
ROOT=$PWD

if [ $# -gt 0 ]; then tasks=("$@"); else tasks=($(ls RTL)); fi

for tool in vcs sg_shell; do
  command -v "$tool" >/dev/null || echo "CẢNH BÁO: không tìm thấy lệnh $tool (chưa nạp môi trường Synopsys?)"
done

printf "%-24s %-14s %s\n" TASK VCS SPYGLASS
for t in "${tasks[@]}"; do
  if [ ! -d "RTL/$t" ]; then echo "$t: không có folder RTL/$t"; continue; fi
  simdir=$ROOT/SimulationLog_Waveform/$t
  sgdir=$ROOT/SpyglassResult/$t
  work=$ROOT/work/$t
  rm -rf "$work"
  mkdir -p "$simdir" "$sgdir" "$work"
  # xóa log cũ để không nhầm kết quả lần chạy trước (ảnh chụp được giữ nguyên)
  rm -f "$simdir"/*.log "$sgdir"/*.log "$sgdir"/*.rpt
  # link code vào work/ để đường dẫn trong lệnh không có dấu cách
  ln -s "$ROOT/RTL/$t" "$work/rtl"
  ln -s "$ROOT/testbench/$t" "$work/tb"

  cd "$work" || exit 1

  # --- VCS (cùng option với run_vcs theo lab guide) ---
  vcs -full64 -sverilog -lca -debug_access+all -kdb -timescale=1ns/100ps \
      -l comp.log rtl/*.sv tb/test.sv tb/*_test_top.sv > /dev/null 2>&1 \
    && ./simv -l sim.log > /dev/null 2>&1
  cp comp.log sim.log "$simdir"/ 2>/dev/null
  sim=$(grep -hoE 'TEST (PASSED|FAILED)' sim.log 2>/dev/null | tail -1)

  # --- Spyglass lint, chỉ RTL ---
  {
    echo "new_project spyglass-1 -force"
    echo "read_file -type verilog {$(echo rtl/*.sv)}"
    echo "current_goal Design_Read -alltop"
    echo "set_option enableSV yes"
    echo "link_design -force"
    echo "current_goal lint/lint_rtl -alltop"
    echo "run_goal"
    echo "exit -force"
  } > lint.tcl
  sg_shell -tcl lint.tcl > spyglass.log 2>&1
  cp spyglass.log "$sgdir"/
  rpt=$(find -L spyglass-1 -path "*lint_rtl*" -name moresimple.rpt 2>/dev/null | head -1)
  [ -n "$rpt" ] && cp "$rpt" "$sgdir"/
  lint=$(grep -m1 'Reported Messages' spyglass.log | sed 's/.*Reported Messages: *//')

  printf "%-24s %-14s %s\n" "$t" "${sim:-LOI:comp.log}" "${lint:-LOI:spyglass.log}"
  cd "$ROOT" || exit 1
done

echo
echo "Còn lại phải làm bằng tay: chụp waveform từng task trong Verdi, ví dụ"
echo "  verdi -ssf work/task1_mux2to1/mux2to1.fsdb &"
echo "rồi lưu ảnh vào SimulationLog_Waveform/<task>/"
