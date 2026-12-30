#!/bin/bash
# Chạy trên server Synopsys của trường, từ trong folder submission_lab2:
#   bash run_on_server.sh              # tất cả task
#   bash run_on_server.sh task1_mem
# Lấy code từ RTL/ và testbench/, ghi log vào SimulationLog_Waveform/ và SpyglassResult/.
# Cần thư viện DesignWare. Nếu nằm chỗ khác:  DW_SIM=/duong/dan/dw/sim_ver bash run_on_server.sh
# File tạm (simv, fsdb, project Spyglass) nằm trong work/, không nộp folder này.
cd "$(dirname "$0")" || exit 1
ROOT=$PWD

if [ $# -gt 0 ]; then tasks=("$@"); else tasks=($(ls RTL)); fi

for tool in vcs sg_shell; do
  command -v "$tool" >/dev/null || echo "CẢNH BÁO: không tìm thấy lệnh $tool (chưa nạp môi trường Synopsys?)"
done

DW_SIM=${DW_SIM:-/usr/synopsys/syn/Q-2019.12-SP5/dw/sim_ver}
[ -f "$DW_SIM/DW_ram_r_w_2c_dff.v" ] || [ -z "$SYNOPSYS" ] || DW_SIM=$SYNOPSYS/dw/sim_ver
if [ ! -f "$DW_SIM/DW_ram_r_w_2c_dff.v" ]; then
  echo "Không tìm thấy DW_ram_r_w_2c_dff.v trong $DW_SIM"
  echo "Tìm bằng: find /usr/synopsys -name DW_ram_r_w_2c_dff.v 2>/dev/null, rồi đặt DW_SIM=<folder đó>"
  exit 1
fi
DW_SIM=$(cd "$DW_SIM" && pwd)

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
      -l comp.log -y "$DW_SIM" +libext+.v +incdir+"$DW_SIM" \
      +incdir+rtl +incdir+tb rtl/*.sv tb/test.sv tb/*_test_top.sv > /dev/null 2>&1 \
    && ./simv -l sim.log > /dev/null 2>&1
  cp comp.log sim.log "$simdir"/ 2>/dev/null
  sim=$(grep -hoE 'TEST (PASSED|FAILED)' sim.log 2>/dev/null | tail -1)

  # --- Spyglass lint, chỉ RTL ---
  {
    echo "new_project spyglass-1 -force"
    echo "read_file -type verilog {$(echo rtl/*.sv)}"
    echo "current_goal Design_Read -alltop"
    echo "set_option enableSV yes"
    echo "set_option incdir {rtl $DW_SIM}"
    echo "set_option y {$DW_SIM}"
    echo "set_option libext {.v}"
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
echo "  verdi -ssf work/task1_mem/mem.fsdb &"
echo "rồi lưu ảnh vào SimulationLog_Waveform/<task>/"
