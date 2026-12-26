#!/bin/sh
# Puts the recipes of the server and of the desktops together for building.
#
#   bootstrap/collect.sh TARGET [DESKTOP LIGHT]
#
# DESKTOP and LIGHT are the directories of MarderLinuxDesktop and
# MarderLinuxLight, normally next to this one. TARGET must not exist yet.
set -eu
umask 022

die() { echo "error: $*" >&2; exit 1; }

[ $# = 1 ] || [ $# = 3 ] || die "usage: collect.sh TARGET [DESKTOP LIGHT]"
top=$(cd "$(dirname "$0")/.." && pwd)
desktop=$(cd "${2:-$top/../MarderLinuxDesktop}" && pwd)
light=$(cd "${3:-$top/../MarderLinuxLight}" && pwd)
[ ! -e "$1" ] || die "$1 exists already"
mkdir -p "$1/desktop"
target=$(cd "$1" && pwd)

for part in bootstrap docs emperor installer publish recipes tests LICENSE; do
	cp -R "$top/$part" "$target/"
done
for repository in "$desktop" "$light"; do
	for part in "$repository"/recipes/* "$repository"/desktop/*; do
		place=${part#"$repository"/}
		[ ! -e "$target/$place" ] || die "$place is in two repositories"
		cp -R "$part" "$target/$place"
	done
	# A desktop only needs packages that come before it
	cat "$repository/bootstrap/packages.list" >> "$target/bootstrap/packages.list"
done
echo "$(($(wc -l < "$target/bootstrap/packages.list"))) packages in $target"
