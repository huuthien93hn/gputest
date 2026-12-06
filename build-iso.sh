#!/usr/bin/env bash
# Dong ISO test VRAM tren Debian 13 (trixie).
# Dat cung thu muc: build-iso.sh, gputest.sh, memtest_vulkan
# AMD/Intel:  sudo ./build-iso.sh
# NVIDIA:     sudo NVIDIA=1 ./build-iso.sh
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "Hãy chạy bằng sudo"; exit 1; }
SRC="$(cd "$(dirname "$0")" && pwd)"
for f in gputest.sh memtest_vulkan; do
  [[ -f "$SRC/$f" ]] || { echo "Thiếu file $f"; exit 1; }
done

apt-get update
apt-get install -y live-build

WORK=/var/tmp/gputest-iso
mkdir -p "$WORK"; cd "$WORK"
lb clean --purge || true
rm -rf config

lb config --distribution trixie --architectures amd64 \
  --binary-images iso-hybrid \
  --archive-areas "main contrib non-free non-free-firmware"

PK=config/package-lists/gputest.list.chroot
printf '%s\n' pciutils libvulkan1 mesa-vulkan-drivers \
  firmware-amd-graphics firmware-misc-nonfree > "$PK"
if [[ "${NVIDIA:-0}" == 1 ]]; then
  printf '%s\n' linux-headers-amd64 nvidia-driver nvidia-vulkan-icd >> "$PK"
fi

INC=config/includes.chroot
mkdir -p $INC/opt/gputest/log $INC/etc/profile.d
install -m 755 "$SRC/gputest.sh" "$SRC/memtest_vulkan" $INC/opt/gputest/
chmod 777 $INC/opt/gputest/log
# tu mo menu o man hinh dau tien
echo '[ "$(tty)" = /dev/tty1 ] && /opt/gputest/gputest.sh' > $INC/etc/profile.d/zz-gputest.sh

lb build
cp ./*.iso "$SRC/gputest.iso"
echo "XONG: $SRC/gputest.iso"
