# Steps shared by the installer and the image script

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
	echo "channel=$later_channel" > "$root/etc/emperor/emperor.conf"
	rm -rf "$root/var/cache/emperor" "$root/etc/emperor/emperor.conf.new"
}

# configure_system HOSTNAME LOCALE KEYMAP TIMEZONE
configure_system() {
	echo "$1" > "$root/etc/hostname"
	echo "LANG=$2" > "$root/etc/locale.conf"
	echo "KEYMAP=$3" > "$root/etc/vconsole.conf"
	[ -f "$root/usr/share/zoneinfo/$4" ] || die "unknown time zone $4"
	ln -sf "../usr/share/zoneinfo/$4" "$root/etc/localtime"
	ln -sf ../run/systemd/resolve/stub-resolv.conf "$root/etc/resolv.conf"
	: > "$root/etc/machine-id"
	inside systemd-sysusers
	inside systemctl preset-all
	inside systemctl enable systemd-networkd systemd-resolved systemd-timesyncd nftables getty@tty1
}

# add_user NAME, reads the password from the standard input
add_user() {
	inside getent group wheel >/dev/null || inside groupadd -r wheel
	inside useradd -m -G wheel -s /usr/bin/bash "$1"
	{ printf '%s:' "$1"; cat; } | inside chpasswd
}

# write_fstab ROOT_PARTUUID EFI_PARTUUID
write_fstab() {
	cat > "$root/etc/fstab" <<EOF
PARTUUID=$1  /      ext4  defaults    0 1
PARTUUID=$2  /boot  vfat  umask=0077  0 2
EOF
}

# install_loader BOOT_DIRECTORY ROOT_PARTUUID
install_loader() {
	kernel=
	for file in "$root"/usr/lib/modules/*/vmlinuz; do kernel=$file; done
	[ -f "$kernel" ] || die "no kernel in the new system"
	mkdir -p "$1/EFI/BOOT" "$1/loader/entries" "$1/moth"
	cp "$root/usr/lib/systemd/boot/efi/systemd-bootx64.efi" "$1/EFI/BOOT/BOOTX64.EFI"
	cp "$kernel" "$1/moth/linux.efi"
	printf 'default moth.conf\ntimeout 3\n' > "$1/loader/loader.conf"
	cat > "$1/loader/entries/moth.conf" <<EOF
title MothLinuxServer
linux /moth/linux.efi
options root=PARTUUID=$2 rootwait rw console=ttyS0,115200 console=tty0
EOF
}
