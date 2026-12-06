#!/usr/bin/env bash
# gputest.sh - menu kiem tra VRAM (Linux). Dat file memtest_vulkan cung thu muc.
DIR="$(cd "$(dirname "$0")" && pwd)"
MT="$DIR/memtest_vulkan"
LOG="/tmp/gputest-log"; mkdir -p "$LOG"

gpus() { lspci -nn 2>/dev/null | grep -Ei 'vga compatible|3d controller|display controller'; }
bar()  { printf '\e[%sm %-58s\e[0m\n' "$1" "$2"; }
pause(){ read -rp "Nhấn Enter để về menu..." _; }

run_test() {
  if [[ ! -x "$MT" ]]; then echo "Thiếu $MT (tải về rồi chmod +x)"; return; fi
  local f="$LOG/vram_$(date +%Y%m%d_%H%M%S).log"
  echo "Nhấn Ctrl+C để dừng. Nhật ký: $f"
  trap : INT
  "$MT" 2>&1 | tee -i "$f"
  trap - INT
}

info() {
  gpus || echo "Không tìm thấy GPU"
  echo
  lspci -k 2>/dev/null | grep -EiA3 'vga|3d|display'
  command -v nvidia-smi >/dev/null && nvidia-smi
}

while true; do
  clear
  bar "44;97" "CÔNG CỤ KIỂM TRA VRAM CARD ĐỒ HỌA"
  echo
  list="$(gpus)"
  if [[ -z "$list" ]]; then bar "41;97" "Không phát hiện GPU"
  else while IFS= read -r l; do bar "42;97" "${l#* }"; done <<<"$list"; fi
  echo
  bar "42;97" "[1] Test VRAM (NVIDIA / AMD / Intel, qua Vulkan)"
  bar "46;97" "[2] Xem thông tin GPU và driver"
  bar "43;30" "[r] Khởi động lại"
  bar "41;97" "[s] Tắt máy"
  bar "44;97" "[q] Thoát"
  echo
  read -rp ">> Nhập lựa chọn: " c || break
  case "$c" in
    1) run_test; pause ;;
    2) info; pause ;;
    r) systemctl reboot; pause ;;
    s) systemctl poweroff; pause ;;
    q) break ;;
  esac
done
