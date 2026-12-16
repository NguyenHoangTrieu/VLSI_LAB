#!/bin/bash
# Compile the DE10-Nano (Cyclone V 5CSEBA6U23I7) project of each task with Quartus Lite -> .sof
# This script only COMPILES. It never programs a board.
# Usage: bash de10nano_build.sh [task_dir ...]     (default: all tasks)
# Needs Quartus Lite 23.1 with Cyclone V device support installed
#   (Cyclone V support is installed in /FPGA Quartus Lite 23.1).
#
# Programming later (board needed, not run here): connect the USB-Blaster II (mini-USB "UART/JTAG" port), then
#   quartus_pgm -l                       # list cables, e.g. "DE-SoC [1-2]"
#   quartus_pgm -c "DE-SoC [1-2]" -m jtag -o "p;output_files/de10nano.sof@2"   # @2 = the FPGA in the JTAG chain
QBIN="${QUARTUS_BIN:-/run/media/nguyenhoangtrieu/New Volume/FPGA/intelFPGA_lite/23.1std/quartus/bin}"
cd "$(dirname "$0")" || exit 1
tasks=("$@"); [ ${#tasks[@]} -eq 0 ] && tasks=(task*/)
devdir="$QBIN/../common/devinfo"
if ! ls "$devdir" 2>/dev/null | grep -qi "cyclonev"; then
  echo "WARNING: no Cyclone V device files in $devdir"
  echo "         Install Cyclone V support (QuartusSetup / cyclonev-23.1std.*.qdz) before compiling."
fi
rc=0
for t in "${tasks[@]}"; do
  t=${t%/}
  echo "=== $t (DE10-Nano) ==="
  w=$(mktemp -d); cp -r "$t" "$w/"          # build in a temp copy, keep the lab folder clean
  if (cd "$w/$t/fpga_de10nano" && "$QBIN/quartus_sh" --flow compile de10nano > compile.log 2>&1); then
    grep -hE "Logic utilization|Total registers|Total pins" "$w/$t/fpga_de10nano"/de10nano.fit.summary | sed 's/^/  /'
    echo "  errors: 0  (compile OK, .sof produced)"
    if [ -n "$KEEP_SOF" ]; then sof=$(ls "$w/$t/fpga_de10nano"/de10nano.sof "$w/$t/fpga_de10nano"/output_files/de10nano.sof 2>/dev/null | head -1)
      if [ -n "$sof" ]; then cp "$sof" "$t/fpga_de10nano/de10nano.sof" && echo "  kept: $t/fpga_de10nano/de10nano.sof"; else echo "  WARNING: no .sof found to keep"; rc=1; fi; fi
  else
    echo "  COMPILE FAILED"; grep -E "^Error" "$w/$t/fpga_de10nano/compile.log" | head -8; rc=1
  fi
  rm -rf "$w"
done
exit $rc
