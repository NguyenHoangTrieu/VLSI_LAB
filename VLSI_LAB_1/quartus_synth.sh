#!/bin/bash
# Synthesis check of every RTL top with Quartus Lite 23.1 (Analysis & Synthesis only, no board needed).
# Target: Cyclone IV E EP4CE6E22C8 (the board used in /FPGA). Reports are kept in a temp dir.
# Usage:  bash quartus_synth.sh                 -> all tops below
#         bash quartus_synth.sh task5_counter4:counter4   -> one "task_dir:top"
QBIN="${QUARTUS_BIN:-/run/media/nguyenhoangtrieu/New Volume/FPGA/intelFPGA_lite/23.1std/quartus/bin}"
cd "$(dirname "$0")" || exit 1
ROOT=$(pwd)
ALL=(
  task1_mux2to1:mux2to1  task1_mux2to1:mux2to1_comb
  task2_mux4to1:mux4to1  task2_mux4to1:mux4to1_idx
  task3_1_hex2led7:hex2led7
  task3_2_bin2dec_2led:bin2dec_2led_m1  task3_2_bin2dec_2led:bin2dec_2led_m2
  task4_1_adder4:adder4_fa  task4_1_adder4:adder4
  task4_3_mult4x4:mult4x4_fa  task4_3_mult4x4:mult4x4_addn
  task5_counter4:counter4
  task6_accum8:accum8
  task7_fsm_seq:fsm_seq
)
items=("$@"); [ ${#items[@]} -eq 0 ] && items=("${ALL[@]}")
rc=0
for it in "${items[@]}"; do
  dir=${it%%:*}; top=${it##*:}
  w=$(mktemp -d); cp "$ROOT/$dir"/rtl/*.sv "$w"/
  {
    echo "set_global_assignment -name FAMILY \"Cyclone IV E\""
    echo "set_global_assignment -name DEVICE EP4CE6E22C8"
    echo "set_global_assignment -name TOP_LEVEL_ENTITY $top"
    for f in "$w"/*.sv; do echo "set_global_assignment -name SYSTEMVERILOG_FILE $(basename "$f")"; done
  } > "$w/proj.qsf"
  echo "PROJECT_REVISION = \"proj\"" > "$w/proj.qpf"
  echo "=== $dir : $top ==="
  if (cd "$w" && "$QBIN/quartus_map" proj > map.log 2>&1); then
    grep -E "^(Info|Warning).*(Analysis & Synthesis was|critical)" "$w/map.log" | head -3
    grep -E "Total (logic elements|registers|pins)" "$w/proj.map.summary" | sed 's/^/  /'
    echo "  warnings: $(grep -c '^Warning' "$w/map.log")"
  else
    echo "  SYNTHESIS FAILED"; grep -E "^Error" "$w/map.log" | head -8; rc=1
  fi
  rm -rf "$w"
done
exit $rc
