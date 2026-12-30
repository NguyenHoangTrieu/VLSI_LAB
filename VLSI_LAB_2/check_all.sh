#!/bin/bash
# Local check without Synopsys tools: lint RTL (Verilator -Wall) + simulate (Verilator >= 5.0).
# The DesignWare RAM is replaced by sim_model/ here. The real one is used by each task's run_vcs.
# Usage: bash check_all.sh [task_dir ...]
cd "$(dirname "$0")" || exit 1
tasks=("$@"); [ ${#tasks[@]} -eq 0 ] && tasks=(task*/)
fail=0
if command -v python3 >/dev/null; then python3 task1_mem/scripts/gen_mem_test.py || fail=1; fi
for t in "${tasks[@]}"; do
  t=${t%/}; top=$(basename "$t"/*_test_top.sv .sv)
  echo "=== $t (top: $top) ==="
  w=$(mktemp -d)
  src=(+incdir+"$t/include" sim_model/DW_ram_r_w_2c_dff.v "$t"/rtl/*.sv "$t"/test.sv "$t/$top.sv")
  verilator --lint-only -sv --timing --timescale 1ns/100ps -Wall -Wno-DECLFILENAME \
    --top-module "$top" "${src[@]}" 2>&1 | grep -A3 "$t/rtl/" \
    && { echo "  [lint] warnings above (rtl/)"; fail=1; } || echo "  [lint] rtl clean"
  if ! verilator --binary --timing -sv --timescale 1ns/100ps -Wno-fatal -Wno-lint -Wno-style \
      --top-module "$top" --Mdir "$w/obj" -o sim "${src[@]}" > "$w/build.log" 2>&1; then
    echo "  [build] FAILED"; tail -15 "$w/build.log"; fail=1; rm -rf "$w"; continue
  fi
  (cd "$w" && ./obj/sim > sim.log 2>&1)
  grep -E "TEST (PASSED|FAILED)|ERROR|done," "$w/sim.log" | head -12
  grep -q "TEST PASSED" "$w/sim.log" && ! grep -q "TEST FAILED" "$w/sim.log" || fail=1
  rm -rf "$w"
done
[ $fail -eq 0 ] && echo "ALL PASSED" || echo "SOME FAILED"
exit $fail
