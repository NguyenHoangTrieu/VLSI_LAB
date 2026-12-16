#!/bin/bash
# Local check without Synopsys tools: simulate (Verilator) + lint RTL (Verilator -Wall).
# Usage: ./check_all.sh [task_dir ...]     (default: all task*/ dirs)
# Needs: verilator >= 5.0. VCS/Verdi/Spyglass flow is in each task's run_vcs.
cd "$(dirname "$0")" || exit 1
tasks=("$@"); [ ${#tasks[@]} -eq 0 ] && tasks=(task*/)
fail=0
for t in "${tasks[@]}"; do
  t=${t%/}; top=$(basename "$t"/*_test_top.sv .sv)
  echo "=== $t (top: $top) ==="
  w=$(mktemp -d)   # build in a temp dir (keeps the lab folder clean)
  # lint: only report warnings that come from rtl/
  verilator --lint-only -sv --timing --timescale 1ns/100ps -Wall -Wno-DECLFILENAME \
    --top-module "$top" "$t"/rtl/*.sv "$t"/test.sv "$t/$top.sv" 2>&1 | grep -A3 "rtl/" \
    && echo "  [lint] warnings above (rtl/)" || echo "  [lint] rtl clean"
  # simulate
  if ! verilator --binary --timing -sv --timescale 1ns/100ps -Wno-fatal -Wno-lint -Wno-style \
      --top-module "$top" --Mdir "$w/obj" -o sim \
      "$t"/rtl/*.sv "$t"/test.sv "$t/$top.sv" > "$w/build.log" 2>&1; then
    echo "  [build] FAILED"; tail -15 "$w/build.log"; fail=1; rm -rf "$w"; continue
  fi
  (cd "$w" && ./obj/sim > sim.log 2>&1)
  grep -E "TEST (PASSED|FAILED)|ERROR" "$w/sim.log" | sort | uniq -c | head -5
  grep -q "TEST PASSED" "$w/sim.log" && ! grep -q "TEST FAILED" "$w/sim.log" || fail=1
  rm -rf "$w"
done
[ $fail -eq 0 ] && echo "ALL PASSED" || echo "SOME FAILED"
exit $fail
