#!/bin/sh
# Creates a disk image for UEFI and BIOS from a signed package repository.
#
#   bootstrap/image.sh REPOSITORY PUBLIC_KEY IMAGE [PACKAGE...]
#
# REPOSITORY holds the packages and their index. SIZE is the size of the image
# in MiB, PASSWORD the password of root and of the user marder. With INSTALLER=1
# the image also contains the repository for marder-install. Needs root.
# An IMAGE with the ending .iso becomes an ISO image, also for sticks with Ventoy.
# It needs the package initramfs, and mksquashfs and xorriso on this computer.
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
password=${PASSWORD:-marder}
work=$(mktemp -d "${TMPDIR:-/var/tmp}/marder-image.XXXXXX")
root=$work/root
emperor=$here/../emperor/emperor
. "$here/../installer/setup.sh"

cleanup() {
	! mountpoint -q "$work/mnt" || umount "$work/mnt"
	unmount_system
	rm -rf --one-file-system "$work"
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM

mkdir -p "$root"
mount_system
install_packages "$repo" "$key" rolling "$@"
configure_system marder C.UTF-8 us UTC
printf '%s\n' "$password" | add_user marder
printf 'root:%s\n' "$password" | inside chpasswd
if [ "${INSTALLER:-0}" = 1 ]; then
	# Older versions of the packages stay in the repository
	mkdir -p "$root/usr/share/marder/repository"
	cp "$repo/index" "$repo/index.sig" "$root/usr/share/marder/repository/"
	awk -F '\t' 'NR > 1 { print $1 "-" $2 "-" $3 ".emperor.tar.zst" }' "$repo/index" | while IFS= read -r file; do
		cp "$repo/$file" "$root/usr/share/marder/repository/" || exit 1
	done
	# Volumes of an old system on the disk must not be opened, or the disk is in use
	mkdir -p "$root/etc/lvm"
	printf 'activation {\n\tauto_activation_volume_list = []\n}\n' > "$root/etc/lvm/lvmlocal.conf"
	[ ! -f "$root/usr/lib/systemd/system/marder-auto.service" ] || inside systemctl enable marder-auto
fi
case $image in *.iso) inside marder-initramfs --live /boot/live.img ;; esac
unmount_system

make_iso() {
	id=$(cat /proc/sys/kernel/random/uuid)
	tree=$work/iso
	mkdir -p "$tree/live"
	mv "$root/boot/live.img" "$work/live.img"
	install_loader "$tree" none
	# Firmware can only read 32 MB of the part for UEFI
	find "$tree/marder" -type f ! -name linux.efi -delete
	mv "$work/live.img" "$tree/marder/live.img"
	{
		grep '^title ' "$tree/loader/entries/marder.conf"
		printf 'linux /marder/linux.efi\ninitrd /marder/live.img\n'
		echo "options marder.medium=$id console=ttyS0,115200 console=tty0"
	} > "$work/entry"
	mv "$work/entry" "$tree/loader/entries/marder.conf"
	truncate -s 31M "$work/efi.img"
	mkfs.fat -F 16 -n MARDER-EFI "$work/efi.img" >/dev/null
	mkdir "$work/mnt"
	mount -t vfat -o loop "$work/efi.img" "$work/mnt"
	cp -R "$tree/EFI" "$tree/loader" "$tree/marder" "$tree/grub" "$work/mnt/"
	umount "$work/mnt"
	mv "$work/efi.img" "$tree/live/efi.img"
	cp "$root/usr/lib/grub/i386-pc/cdcore.img" "$tree/grub/"
	mksquashfs "$root" "$tree/live/system.sfs" -comp zstd -noappend -quiet -no-progress
	: > "$tree/live/$id"
	# Tells Ventoy that this system finds its image without help
	echo "VENTOY COMPATIBLE" > "$tree/ventoy.dat"
	rm -f "$image"
	xorriso -as mkisofs -quiet -iso-level 3 -R -V MARDER_INSTALL -o "$image" \
		-b grub/cdcore.img -no-emul-boot -boot-load-size 4 -boot-info-table \
		-eltorito-alt-boot -e live/efi.img -no-emul-boot "$tree"
}
case $image in *.iso) make_iso; echo "$image is ready"; exit ;; esac

root_id=$(cat /proc/sys/kernel/random/uuid)
efi_id=$(cat /proc/sys/kernel/random/uuid)
write_fstab "PARTUUID=$root_id" "$efi_id"

efi_size=256
mkdir -p "$work/efi"
install_loader "$work/efi" "PARTUUID=$root_id"
truncate -s ${efi_size}M "$work/efi.img"
mkfs.fat -F 32 -n MARDER-EFI "$work/efi.img" >/dev/null
mkdir "$work/mnt"
mount -t vfat -o loop "$work/efi.img" "$work/mnt"
cp -R "$work/efi/." "$work/mnt/"
umount "$work/mnt"

root_size=$((size - efi_size - 3))
truncate -s ${root_size}M "$work/root.img"
mke2fs -q -t ext4 -L marder-root -d "$root" "$work/root.img"

rm -f "$image"
truncate -s "${size}M" "$image"
sfdisk -q "$image" <<EOF
label: gpt
start=2MiB, size=${efi_size}MiB, type=uefi, name=marder-efi, uuid=$efi_id
start=$((efi_size + 2))MiB, size=${root_size}MiB, type=linux, name=marder-root, uuid=$root_id
start=1MiB, size=1MiB, type=21686148-6449-6E6F-744E-656564454649, name=marder-bios
EOF
dd if="$work/efi.img" of="$image" bs=1M seek=2 conv=notrunc,sparse status=none
dd if="$work/root.img" of="$image" bs=1M seek=$((efi_size + 2)) conv=notrunc,sparse status=none
install_bios_loader "$image" /none
echo "$image is ready"
