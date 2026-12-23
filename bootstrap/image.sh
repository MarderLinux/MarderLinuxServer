#!/bin/sh
# Creates a disk image for UEFI from a signed package repository.
#
#   bootstrap/image.sh REPOSITORY PUBLIC_KEY IMAGE [PACKAGE...]
#
# REPOSITORY holds the packages and their index. SIZE is the size of the image
# in MiB, PASSWORD the password of root and of the user moth. Needs root.
set -eu
umask 022

[ $# -ge 3 ] || { echo "usage: image.sh REPOSITORY PUBLIC_KEY IMAGE [PACKAGE...]" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$1" && pwd)
key=$2
image=$3
shift 3
[ $# -gt 0 ] || set -- server
size=${SIZE:-4096}
password=${PASSWORD:-moth}
work=$(mktemp -d "${TMPDIR:-/var/tmp}/moth-image.XXXXXX")
root=$work/root

cleanup() {
	for dir in dev proc sys; do
		! mountpoint -q "$root/$dir" || umount "$root/$dir"
	done
	rm -rf --one-file-system "$work"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

mkdir -p "$root/dev" "$root/proc" "$root/sys" "$root/etc/emperor/keys"
for dir in dev proc sys; do mount --bind "/$dir" "$root/$dir"; done
cp "$key" "$root/etc/emperor/keys/"
printf 'channel=rolling\nserver=file://%s\n' "$repo" > "$root/etc/emperor/emperor.conf"
sh "$here/../emperor/emperor" --root "$root" update
sh "$here/../emperor/emperor" --root "$root" -y install "$@"
echo 'channel=rolling' > "$root/etc/emperor/emperor.conf"
rm -rf "$root/var/cache/emperor" "$root/etc/emperor/emperor.conf.new"

# Settings of the image
inside() { chroot "$root" /usr/bin/env -i PATH=/usr/bin LC_ALL=C "$@"; }
inside systemd-sysusers
inside useradd -m -s /usr/bin/bash moth
printf 'root:%s\nmoth:%s\n' "$password" "$password" | inside chpasswd
inside systemctl preset-all >/dev/null 2>&1 || true
inside systemctl enable systemd-networkd systemd-resolved systemd-timesyncd nftables getty@tty1
inside systemctl disable sshd 2>/dev/null || true
ln -sf ../run/systemd/resolve/stub-resolv.conf "$root/etc/resolv.conf"
ln -sf ../usr/share/zoneinfo/UTC "$root/etc/localtime"
echo 'LANG=C.UTF-8' > "$root/etc/locale.conf"
echo uninitialized > "$root/etc/machine-id"
cat > "$root/etc/fstab" <<'EOF'
PARTLABEL=moth-root  /      ext4  defaults         0 1
PARTLABEL=moth-efi   /boot  vfat  umask=0077       0 2
EOF
for dir in dev proc sys; do umount "$root/$dir"; done

# The kernel starts directly from the firmware
kernel=$(ls "$root"/usr/lib/modules/*/vmlinuz | sort -V | tail -n 1)
efi_size=128
mkdir -p "$work/efi/EFI/BOOT" "$work/mnt"
cp "$kernel" "$work/efi/EFI/BOOT/BOOTX64.EFI"
truncate -s ${efi_size}M "$work/efi.img"
mkfs.fat -F 32 -n MOTH-EFI "$work/efi.img" >/dev/null
mount -o loop "$work/efi.img" "$work/mnt"
cp -R "$work/efi/." "$work/mnt/"
umount "$work/mnt"

root_size=$((size - efi_size - 2))
truncate -s ${root_size}M "$work/root.img"
mke2fs -q -t ext4 -L moth-root -d "$root" "$work/root.img"

rm -f "$image"
truncate -s "${size}M" "$image"
sfdisk -q "$image" <<EOF
label: gpt
start=1MiB, size=${efi_size}MiB, type=uefi, name=moth-efi
start=$((efi_size + 1))MiB, size=${root_size}MiB, type=linux, name=moth-root
EOF
dd if="$work/efi.img" of="$image" bs=1M seek=1 conv=notrunc,sparse status=none
dd if="$work/root.img" of="$image" bs=1M seek=$((efi_size + 1)) conv=notrunc,sparse status=none
echo "$image is ready"
