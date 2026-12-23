#!/bin/bash
# Mở waveform trong Verdi với tín hiệu đã chọn sẵn, chỉ cần chụp màn hình.
#   bash wave.sh          # lần lượt cả 9 task
#   bash wave.sh task5    # một task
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
run task1_mux2to1        800  x_s y_s s_s m_s m_comb_s
run task2_mux4to1        6400 d0_s d1_s d2_s d3_s 's_s[1:0]' m_s m_idx_s
run task3_1_hex2led7     1700 'hex_in_s[3:0]' 'led_7_out_s[6:0]'
run task3_2_bin2dec_2led 1700 'v_s[3:0]' 'd1_m1_s[6:0]' 'd0_m1_s[6:0]' 'd1_m2_s[6:0]' 'd0_m2_s[6:0]'
run task4_1_adder4       2000 'a_s[3:0]' 'b_s[3:0]' cin_s 's_fa_s[3:0]' cout_fa_s 's_s[3:0]' cout_s
run task4_3_mult4x4      2000 'a_s[3:0]' 'b_s[3:0]' 'p_fa_s[7:0]' 'p_addn_s[7:0]'
run task5_counter4       7000 clk_s rst_n_s 'count_s[3:0]'
run task6_accum8         3000 clk_s rst_n_s 'a_s[7:0]' 's_s[7:0]' carry_s overflow_s
run task7_fsm_seq        3000 clk_s rst_n_s w_s z_s
[ $n -eq 0 ] && echo "Không có task nào tên bắt đầu bằng '$want'"
