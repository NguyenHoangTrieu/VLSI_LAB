#!/bin/bash
# Mở waveform trong Verdi với tín hiệu đã chọn sẵn, chỉ cần chụp màn hình.
#   bash wave.sh          # lần lượt cả 2 task
#   bash wave.sh task2    # một task
# Cần chạy run_on_server.sh trước (để có file .fsdb trong work/).
cd "$(dirname "$0")" || exit 1
ROOT=$PWD

show() {   # show <task> <zoom_end, đơn vị 100ps> <tín hiệu...>
  local t=$1 zend=$2; shift 2
  local dir=$ROOT/work/$t fsdb top sig
  fsdb=$(ls "$dir"/*.fsdb 2>/dev/null | head -1)
  if [ -z "$fsdb" ]; then echo "$t: chưa có .fsdb, chạy: bash run_on_server.sh $t"; return; fi
  top=$(basename "$ROOT"/testbench/"$t"/*_test_top.sv .sv)
  {
    echo "Magic 271485"
    echo "viewPort 0 27 1800 500 220 80"
    echo "openDirFile -d / \"\" \"$fsdb\""
    echo "signalSpacing 5"
    echo "zoom 0.000000 $zend.000000"
    echo "cursor 0.000000"
    echo "marker 0.000000"
    echo "top 0"
    echo "addGroup \"$t\""
    echo "activeDirFile \"\" \"$fsdb\""
    for sig in "$@"; do
      case $sig in
        *\[*) echo "addSignal -h 20 -UNSIGNED -HEX /$top/$sig" ;;
        *)    echo "addSignal -h 20 /$top/$sig" ;;
      esac
    done
  } > "$dir/wave.rc"
  echo "== $t -> chụp, lưu thành $t.png, rồi đóng Verdi"
  (cd "$dir" && verdi -ssf "$fsdb" -sswr wave.rc > /dev/null 2>&1)
}

want=${1:-task}
run() { case $1 in "$want"*) n=$((n+1)); [ $n -gt 1 ] && read -rp "Enter để mở $1... "; show "$@" ;; esac; }
n=0
run task1_mem  4500 clk_s rst_n_s en_w_n_s 'addr_w_s[2:0]' 'data_w_s[7:0]' en_r_n_s 'addr_r_s[2:0]' data_r_a_s 'data_r_s[7:0]'
run task2_fifo 4000 clk_s rst_n_s req_w_n_s 'data_w_s[7:0]' req_r_n_s data_r_a_s 'data_r_s[7:0]' fifo_full_s fifo_empty_s
[ $n -eq 0 ] && echo "Không có task nào tên bắt đầu bằng '$want'"
