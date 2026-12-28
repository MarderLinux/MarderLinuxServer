#!/bin/sh
# Builds the packages in packages.list inside the temporary system and
# replaces its files with them (stage 3).
#
#   bootstrap/packages.sh DIRECTORY
#
# The packages are written to DIRECTORY/root/build/packages.
set -eu

[ $# = 1 ] || { echo "usage: packages.sh DIRECTORY" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
top=$(cd "$1" && pwd)
root=$top/root
jobs=${JOBS:-$(nproc)}

mkdir -p "$root/build/repo" "$root/build/sources" "$root/build/packages" "$root/build/log" "$root/build/work"
rm -rf "$root/build/repo.new"
mkdir "$root/build/repo.new"
cp -R "$here/../emperor" "$here/../installer" "$here/../recipes" "$root/build/repo.new/"
# Only a tree of collect.sh has the desktops
[ ! -d "$here/../desktop" ] || cp -R "$here/../desktop" "$root/build/repo.new/"
rm -rf "$root/build/repo"
mv "$root/build/repo.new" "$root/build/repo"

cleanup() {
	for dir in dev proc sys; do
		! mountpoint -q "$root/$dir" || umount "$root/$dir"
	done
}
trap cleanup EXIT
trap 'exit 1' HUP INT TERM
for dir in dev proc sys; do
	mountpoint -q "$root/$dir" || mount --bind "/$dir" "$root/$dir"
done

inside() {
	chroot "$root" /usr/bin/env -i HOME=/root TERM=dumb PATH=/usr/bin LC_ALL=C JOBS="$jobs" \
		SOURCES=/build/sources WORK=/build/work "$@"
}

# Copies of all sources, for downloads that have disappeared or changed
mirror=https://github.com/MarderLinux/packages/releases/download/sources

# matches CHECKSUM FILE
matches() { [ -f "$2" ] && [ "$(sha256sum "$2" | cut -d ' ' -f 1)" = "$1" ]; }
# fetch CHECKSUM URL FILE
fetch() { curl -fsSL --retry 3 --proto '=https' -o "$3" "$2" && matches "$1" "$3"; }
# from_mirror CHECKSUM NAME FILE
from_mirror() {
	for place in "$mirror" "$mirror-2" "$mirror-3" "$mirror-4"; do ! fetch "$1" "$place/$2" "$3" || return 0; done
	return 1
}

while read -r name; do
	recipe=$here/../recipes/$name
	version=$(cat "$recipe/version")-$(cat "$recipe/release")
	set -- "$root/build/packages/$name-$version-"*.emperor.tar.zst
	if [ ! -f "$1" ]; then
		if [ -f "$recipe/sources" ]; then
			paste -d ' ' "$recipe/checksums" "$recipe/sources" | while read -r sum url; do
				file=${url##*/}
				# Another recipe can have a file with the same name
				matches "$sum" "$top/src/$file" || {
					copy=$(printf '%s' "$sum" | cut -c 1-12)-$(printf '%s' "$file" | tr -c 'A-Za-z0-9._-' _)
					fetch "$sum" "$url" "$top/src/$file.part" || from_mirror "$sum" "$copy" "$top/src/$file.part" || {
						echo "error: cannot fetch $url or it has changed" >&2
						exit 1
					}
					mv "$top/src/$file.part" "$top/src/$file"
				}
				matches "$sum" "$root/build/sources/$file" || cp "$top/src/$file" "$root/build/sources/$file"
			done
		fi
		echo "$(date +%H:%M) $name $version"
		inside /usr/bin/bash /build/repo/emperor/emperor-build "/build/repo/recipes/$name" /build/packages \
			> "$root/build/log/$name.log" 2>&1 < /dev/null || {
			tail -n 25 "$root/build/log/$name.log"
			echo "error: $name failed, see $root/build/log/$name.log"
			exit 1
		}
	fi
	[ "$(sed -n 's/^version: //p' "$root/var/lib/emperor/installed/$name/info" 2>/dev/null)" != "$version" ] || continue
	files=
	for part in "$here"/../recipes/*/part-of; do
		[ "$(cat "$part")" = "$name" ] || continue
		part=${part%/part-of}
		files="$files $(cd "$root" && ls build/packages/"${part##*/}-$version-"*.emperor.tar.zst)"
	done
	files="$files $(cd "$root" && ls build/packages/"$name-$version-"*.emperor.tar.zst)"
	# shellcheck disable=SC2086
	inside /usr/bin/bash /build/repo/emperor/emperor -y --unsigned --overwrite install $files \
		>> "$root/build/log/$name.log" 2>&1 < /dev/null || {
		tail -n 25 "$root/build/log/$name.log"
		echo "error: $name cannot be installed"
		exit 1
	}
done < "$here/packages.list"
echo "packages ready in $root/build/packages"
