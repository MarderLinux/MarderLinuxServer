# Steps shared by the installer and the image script

# Where installed systems get their updates
online='https://github.com/MarderLinux/packages/releases/download/{channel}-{arch}'

die() { echo "error: $*" >&2; exit 1; }

inside() { chroot "$root" /usr/bin/env -i PATH=/usr/bin LC_ALL=C "$@"; }

mount_system() {
	for dir in dev proc sys; do
		mkdir -p "$root/$dir"
		mountpoint -q "$root/$dir" || mount --bind "/$dir" "$root/$dir"
	done
}

unmount_system() {
	for dir in dev proc sys; do
		! mountpoint -q "$root/$dir" || umount "$root/$dir"
	done
}

# use_repository ROOT REPOSITORY KEY, fails when the packages are not signed with the key
use_repository() {
	read -r _ _ media_channel _ < "$2/index"
	mkdir -p "$1/etc/emperor/keys"
	cp "$3" "$1/etc/emperor/keys/"
	printf 'channel=%s\nserver=file://%s\n' "$media_channel" "$2" > "$1/etc/emperor/emperor.conf"
	sh "$emperor" --root "$1" update
}

# install_packages REPOSITORY KEY CHANNEL PACKAGE..., the channel is for later updates
install_packages() {
	use_repository "$root" "$1" "$2"
	later_channel=$3
	shift 3
	sh "$emperor" --root "$root" -y install "$@"
	printf 'channel=%s\nserver=%s\n' "$later_channel" "$online" > "$root/etc/emperor/emperor.conf"
	rm -rf "$root/var/cache/emperor" "$root/etc/emperor/emperor.conf.new"
}

# configure_system HOSTNAME LOCALE KEYMAP TIMEZONE
configure_system() {
	echo "$1" > "$root/etc/hostname"
	echo "LANG=$2" > "$root/etc/locale.conf"
	echo "KEYMAP=$3" > "$root/etc/vconsole.conf"
	# The login window and the desktop need the names of X11 for the same keyboard
	[ ! -f "$root/usr/share/systemd/kbd-model-map" ] || awk -v k="$3" '$1 == k {
		split("LAYOUT MODEL VARIANT OPTIONS", name, " ")
		for (i = 1; i <= 4; i++) if ($(i + 1) != "" && $(i + 1) != "-") print "XKB" name[i] "=" $(i + 1)
		exit }' "$root/usr/share/systemd/kbd-model-map" >> "$root/etc/vconsole.conf"
	# Not every keyboard is in that list
	if ! grep -q '^XKBLAYOUT=' "$root/etc/vconsole.conf"; then
		layout=${3%%[-_.]*}
		[ "$layout" != uk ] || layout=gb
		[ ! -f "$root/usr/share/X11/xkb/symbols/$layout" ] || echo "XKBLAYOUT=$layout" >> "$root/etc/vconsole.conf"
	fi
	# Plasma has settings of its own for the keyboard
	if [ -x "$root/usr/bin/kwin_wayland" ] && grep -q '^XKBLAYOUT=' "$root/etc/vconsole.conf"; then
		mkdir -p "$root/etc/xdg"
		{
			printf '[Layout]\nUse=true\n'
			sed -n 's/^XKBLAYOUT=/LayoutList=/p; s/^XKBVARIANT=/VariantList=/p; s/^XKBMODEL=/Model=/p
				s/^XKBOPTIONS=\(.*\)/ResetOldOptions=true\nOptions=\1/p' "$root/etc/vconsole.conf"
		} > "$root/etc/xdg/kxkbrc"
	fi
	[ -f "$root/usr/share/zoneinfo/$4" ] || die "unknown time zone $4"
	ln -sf "../usr/share/zoneinfo/$4" "$root/etc/localtime"
	ln -sf ../run/systemd/resolve/stub-resolv.conf "$root/etc/resolv.conf"
	: > "$root/etc/machine-id"
	# This file comes with the desktop and names the system MarderLinuxOS
	[ ! -f "$root/usr/share/marder/os-release" ] || ln -sf ../usr/share/marder/os-release "$root/etc/os-release"
	inside systemd-sysusers
	inside systemctl preset-all
	inside systemctl enable systemd-networkd systemd-resolved systemd-timesyncd nftables getty@tty1
}

# add_user NAME [-e], reads the password from the standard input, with -e as a hash
add_user() {
	inside getent group wheel >/dev/null || inside groupadd -r wheel
	inside useradd -m -G wheel -s /usr/bin/bash "$1"
	# Members of pipewire may use real-time priority for sound
	! inside getent group pipewire >/dev/null || inside usermod -aG pipewire "$1"
	{ printf '%s:' "$1"; cat; } | inside chpasswd ${2:+"$2"}
}

# write_fstab ROOT EFI_PARTUUID, ROOT is PARTUUID=... or a device
write_fstab() {
	cat > "$root/etc/fstab" <<EOF
$1  /      ext4  defaults    0 1
PARTUUID=$2  /boot  vfat  umask=0077  0 2
EOF
}

# install_loader BOOT_DIRECTORY ROOT [UUID], the UUID belongs to an encrypted partition
install_loader() {
	kernel=
	for file in "$root"/usr/lib/modules/*/vmlinuz; do kernel=$file; done
	[ -f "$kernel" ] || die "no kernel in the new system"
	title=$(sed -n 's/^NAME="\(.*\)"$/\1/p' "$root/etc/os-release" 2>/dev/null) || true
	mkdir -p "$1/EFI/BOOT" "$1/loader/entries" "$1/marder"
	cp "$root/usr/lib/systemd/boot/efi/systemd-bootx64.efi" "$1/EFI/BOOT/BOOTX64.EFI"
	# For firmware with 32 bits
	[ ! -f "$root/usr/lib/grub/i386-efi/bootia32.efi" ] || cp "$root/usr/lib/grub/i386-efi/bootia32.efi" "$1/EFI/BOOT/BOOTIA32.EFI"
	cp "$kernel" "$1/marder/linux.efi"
	printf 'default marder.conf\ntimeout 3\n' > "$1/loader/loader.conf"
	{
		echo "title ${title:-MarderLinuxServer}"
		echo "linux /marder/linux.efi"
		[ -z "${3:-}" ] || echo "initrd /marder/initramfs.img"
		echo "options root=$2 ${3:+marder.crypt=$3 }rootwait ro console=ttyS0,115200 console=tty0"
	} > "$1/loader/entries/marder.conf"
	# GRUB reads the same entries
	mkdir -p "$1/grub"
	printf 'set timeout=3\nset default=marder\nblscfg\n' > "$1/grub/grub.cfg"
	[ ! -f "$root/usr/bin/marder-microcode" ] || bash "$root/usr/bin/marder-microcode" "$1" "$root"
}

# hp_loader BOOT_DIRECTORY VENDOR SIZE, computers from HP only start a built-in disk that looks like Windows
hp_loader() {
	case $(cat "$2" 2>/dev/null) in HP|HP\ *|Hewlett-Packard*) ;; *) return 0 ;; esac
	case $(cat "$3" 2>/dev/null) in
	64) file=$1/EFI/BOOT/BOOTX64.EFI ;;
	32) file=$1/EFI/BOOT/BOOTIA32.EFI ;;
	*) return 0 ;;
	esac
	[ -f "$file" ] || return 0
	mkdir -p "$1/EFI/Microsoft/Boot"
	cp "$file" "$1/EFI/Microsoft/Boot/bootmgfw.efi"
	# The menu would show this copy as Windows
	echo "auto-entries no" >> "$1/loader/loader.conf"
}

# number VALUE BYTES, writes a number for the firmware
number() {
	value=$1
	left=$2
	while [ "$left" -gt 0 ]; do
		printf "\\$(printf %03o $((value % 256)))"
		value=$((value / 256))
		left=$((left - 1))
	done
}

# wide TEXT, writes a text with two bytes for every letter
wide() {
	for code in $(printf %s "$1" | od -An -v -tu1) 0; do number "$code" 2; done
}

# boot_entry NAME SECTOR PARTUUID SYSTEM FILE VARIABLES, puts a loader first in the start menu of the firmware.
# SYSTEM is the directory of the partition in /sys
boot_entry() {
	[ -d "$6" ] && [ ${#3} = 36 ] || return 1
	vendor=8be4df61-93ca-11d2-aa0d-00e098032b8c
	entry=$(mktemp -d) || return 1
	{
		number 0x0104 2
		number 42 2
		number "$(cat "$4/partition")" 4
		number $(($(cat "$4/start") * 512 / $2)) 8
		number $(($(cat "$4/size") * 512 / $2)) 8
		for at in 7 5 3 1 12 10 17 15 20 22 25 27 29 31 33 35; do
			number "0x$(echo "$3" | cut -c "$at-$((at + 1))")" 1
		done
		number 0x0202 2
		wide "$5" > "$entry/path"
		number 0x0404 2
		number $(($(wc -c < "$entry/path") + 4)) 2
		cat "$entry/path"
		number 0xff7f 2
		number 4 2
	} > "$entry/device"
	{
		number 7 4
		number 1 4
		number "$(wc -c < "$entry/device")" 2
		wide "$1"
		cat "$entry/device"
	} > "$entry/new"
	free=
	slot=0
	while [ "$slot" -lt 256 ]; do
		name=$(printf %04X "$slot")
		if [ ! -e "$6/Boot$name-$vendor" ]; then free=${free:-$slot}
		elif cmp -s "$entry/new" "$6/Boot$name-$vendor"; then free=$slot; break; fi
		slot=$((slot + 1))
	done
	name=$(printf %04X "${free:-0}")
	{
		number 7 4
		number "${free:-0}" 2
		if [ -f "$6/BootOrder-$vendor" ]; then
			for slot in $(od -An -v -tu2 -j4 "$6/BootOrder-$vendor"); do
				[ "$slot" = "${free:-0}" ] || number "$slot" 2
			done
		fi
	} > "$entry/order"
	# The firmware wants every variable in one piece
	[ -n "$free" ] &&
		{ cmp -s "$entry/new" "$6/Boot$name-$vendor" || dd if="$entry/new" of="$6/Boot$name-$vendor" bs=64k status=none 2>/dev/null; } &&
		cmp -s "$entry/new" "$6/Boot$name-$vendor" &&
		dd if="$entry/order" of="$6/BootOrder-$vendor" bs=64k status=none 2>/dev/null
	state=$?
	rm -rf "$entry"
	return $state
}
# processor_packages CPUINFO, names the updates for the processor. In a virtual machine the host loads them
processor_packages() {
	if grep -q '^flags.* hypervisor' "$1"; then return; fi
	case $(sed -n 's/^vendor_id[^:]*: //p' "$1" | head -n 1) in
	GenuineIntel) echo microcode-intel ;;
	AuthenticAMD) echo microcode-amd ;;
	esac
}

# firmware_packages DRIVERS, names the packages that the network cards of this computer need
firmware_packages() {
	for card in "$1"/bnx2/*:* "$1"/bnx2x/*:* "$1"/r8169/*:*; do
		[ -e "$card" ] || continue
		echo firmware-network
		break
	done
}

# hardware_packages DEVICES, names the firmware for the PCI devices of a desktop computer
hardware_packages() {
	for device in "$1"/*; do
		[ -r "$device/class" ] && [ -r "$device/vendor" ] || continue
		read -r class < "$device/class"
		read -r vendor < "$device/vendor"
		case $class:$vendor in
		0x03*:0x1002|0x03*:0x8086) echo firmware-graphics ;;
		0x03*:0x10de) echo firmware-nvidia ;;
		0x0280*:0x8086) echo firmware-wireless-intel ;;
		0x0280*) echo firmware-wireless ;;
		0x0200*:0x10ec) echo firmware-network ;;
		0x0401*:0x8086|0x0403*:0x8086) echo firmware-sound; echo firmware-sound-intel ;;
		0x0403*:0x1022|0x0403*:0x1102) echo firmware-sound ;;
		esac
	done | sort -u
}

# usb_packages DEVICES, names the firmware for WiFi and Bluetooth adapters on USB, or SDIO as in tablets
usb_packages() {
	for alias in "$1"/*/modalias; do
		[ -r "$alias" ] || continue
		read -r alias < "$alias"
		# Bluetooth of Intel belongs to a WiFi card that is found on the PCI bus
		case $alias in usb:v8087*) continue ;; esac
		for module in $(modprobe -qR "$alias"); do
			case $(modinfo -F filename "$module" 2>/dev/null) in
			*/net/wireless/*|*/bluetooth/*|*/staging/rtl*) echo firmware-wireless ;;
			esac
		done
	done | sort -u
}

# tablet_packages DEVICES, names the firmware for the sound of Atom processors
tablet_packages() {
	for device in "$1"/80860F28:* "$1"/808622A8:*; do
		[ ! -e "$device" ] || printf 'firmware-sound\nfirmware-sound-intel\n'
	done | sort -u
}

little_endian() {
	value=$1
	for _ in 1 2 3 4 5 6 7 8; do
		printf "\\$(printf %03o $((value % 256)))"
		value=$((value / 256))
	done
}

# install_bios_loader DISK [UEFI], for computers without UEFI, that directory only exists after a start with UEFI. Needs a partition of 1 MiB at 1 MiB
install_bios_loader() {
	files=$root/usr/lib/grub/i386-pc
	first=2048
	[ "$(wc -c < "$files/core.img")" -le 1048576 ] || die "the boot loader is too big"
	dd if="$files/core.img" of="$1" bs=512 seek=$first conv=notrunc status=none
	# The rest of the image follows its first sector, bytes 440 to 511 belong to the partition table
	little_endian $((first + 1)) | dd of="$1" bs=1 seek=$((first * 512 + 500)) conv=notrunc status=none
	dd if="$files/boot.img" of="$1" bs=440 count=1 conv=notrunc status=none
	little_endian $first | dd of="$1" bs=1 seek=92 conv=notrunc status=none
	# Some old computers only start disks with an active partition, some with UEFI ignore such disks
	[ -d "${2:-/sys/firmware/efi}" ] || printf '\200' | dd of="$1" bs=1 seek=446 conv=notrunc status=none
}
