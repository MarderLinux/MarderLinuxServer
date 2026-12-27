#!/bin/bash
# Builds recipes in a new system that is made of the published packages, and
# tries each package in a second system that has only what the package asks for.
#
#   build.sh WORK RESULTS NAME...
#
# RESULTS gets one text file for every recipe.
set -uo pipefail
export LC_ALL=C

top=$(cd "$(dirname "$0")/../.." && pwd)
work=$1
results=$2
shift 2
root=$work/root
clean=$work/clean
recipes=$top/recipes
server='https://github.com/MarderLinux/packages/releases/download/{channel}-{arch}'
mkdir -p "$work" "$results"

list() { [ ! -f "$1" ] || awk NF "$1"; }
main_recipe() { if [ -f "$recipes/$1/part-of" ]; then cat "$recipes/$1/part-of"; else echo "$1"; fi; }
published() { awk -F '\t' -v n="$1" 'NR > 1 && $1 == n { print $2 }' "$work/index"; }
emperor() { sh "$top/emperor/emperor" -y "$@" < /dev/null; }

# system DIRECTORY PACKAGE... makes a system with these packages
system() {
	local dir=$1
	shift
	mkdir -p "$dir/etc/emperor/keys" "$dir/dev" "$dir/proc" "$dir/sys"
	cp "$top/emperor/keys/"*.pem "$dir/etc/emperor/keys/"
	printf 'channel=rolling\nserver=%s\n' "$server" > "$dir/etc/emperor/emperor.conf"
	for name in dev proc sys; do mount --bind "/$name" "$dir/$name" || return 1; done
	emperor --root "$dir" update && emperor --root "$dir" install "$@"
}

# parts NAME prints the recipe and everything that is built with it
parts() {
	echo "$1"
	for file in "$recipes"/*/part-of; do
		[ "$(cat "$file")" != "$1" ] || basename "$(dirname "$file")"
	done
}

# is_new NAME, when the published package has another version or does not exist
is_new() {
	local recipe
	recipe=$recipes/$(main_recipe "$1")
	[ "$(published "$1")" != "$(cat "$recipe/version")-$(cat "$recipe/release")" ]
}

# packages NAME... prints the files that this run has built for these recipes and their dependencies
packages() {
	local name part
	for name; do
		[[ " $seen " != *" $name "* ]] || continue
		seen="$seen $name"
		[ -d "$recipes/$name" ] || continue
		for part in $(list "$recipes/$name/depends"); do packages "$part"; done
		ls "$root/build/packages/$name-$(cat "$recipes/$(main_recipe "$name")/version")-"[0-9]*.emperor.tar.zst 2>/dev/null
	done
}

check_recipe() {
	local name=$1 recipe=$recipes/$1 part file other
	for file in version release about build; do
		[ -s "$recipe/$file" ] || { echo "the file $file is missing"; return 1; }
	done
	for part in $(parts "$name"); do
		if grep -rlI $'\r' "$recipes/$part"; then echo "these files have Windows line endings"; return 1; fi
		for file in depends builddepends; do
			for other in $(list "$recipes/$part/$file"); do
				[ -d "$recipes/$other" ] || { echo "$part: there is no recipe $other in $file"; return 1; }
			done
		done
	done
	if list "$recipe/sources" | grep -v '^https://'; then echo "sources need https"; return 1; fi
	[ "$(list "$recipe/sources" | wc -l)" = "$(list "$recipe/checksums" | wc -l)" ] ||
		{ echo "every source needs a checksum"; return 1; }
}

fetch_sources() {
	local recipe=$recipes/$1 sum url file try
	rm -rf "$root/build/sources"
	mkdir -p "$root/build/sources"
	while read -r sum url; do
		[ -n "$url" ] || continue
		file=$root/build/sources/${url##*/}
		for try in 1 2 3; do
			curl -fsSL --retry 3 --connect-timeout 30 --proto '=https' -A ci-check -o "$file" "$url" && break
			[ "$try" -lt 3 ] || { echo "cannot fetch $url"; return 1; }
			sleep 10
		done
		[ "$(sha256sum < "$file" | cut -d ' ' -f 1)" = "$sum" ] ||
			{ echo "wrong checksum: $url has $(sha256sum < "$file" | cut -d ' ' -f 1)"; return 1; }
	done < <(paste -d ' ' <(list "$recipe/checksums") <(list "$recipe/sources"))
}

# Installs what the recipe names. New packages come from this run, all others from the server
install_needs() {
	local name part other online=
	for part in $(parts "$1"); do
		for other in $(list "$recipes/$part/depends") $(list "$recipes/$part/builddepends"); do
			[ "$(main_recipe "$other")" != "$1" ] || continue
			if is_new "$(main_recipe "$other")"; then
				[ -d "$root/var/lib/emperor/installed/$other" ] || { echo "$other is not installed"; return 1; }
			else
				online="$online $other"
			fi
		done
	done
	# shellcheck disable=SC2086
	[ -z "$online" ] || emperor --root "$root" install $online
}

# A build has no network, everything has to be in the sources
build_package() {
	rm -rf "$root/build/work" "$root/build/output"
	mkdir -p "$root/build/work" "$root/build/output"
	unshare --net timeout 9000 chroot "$root" /usr/bin/env -i HOME=/root TERM=dumb PATH=/usr/bin LC_ALL=C \
		JOBS="$(nproc)" SOURCES=/build/sources WORK=/build/work \
		/usr/bin/bash /build/repo/emperor/emperor-build "/build/repo/recipes/$1" /build/output < /dev/null || return 1
	mv "$root/build/output/"* "$root/build/packages/"
}

# Tries the package in a system without the tools for building
try_package() {
	local name files loader=/usr/lib/ld-linux-x86-64.so.2 path out bad= first word
	umount "$clean/dev" "$clean/proc" "$clean/sys" 2>/dev/null
	rm -rf --one-file-system "$clean"
	mkdir -p "$clean/var/cache/emperor"
	cp -al "$root/var/cache/emperor/." "$clean/var/cache/emperor/" 2>/dev/null
	system "$clean" filesystem glibc > "$work/clean.log" 2>&1 || { cat "$work/clean.log"; return 1; }
	seen=
	# shellcheck disable=SC2046
	files=$(packages $(parts "$1") | sort -u)
	# shellcheck disable=SC2086
	emperor --root "$clean" --unsigned install $files || return 1
	echo "Installed without conflicts."
	while read -r path; do
		if [ "$(head -c 4 "$clean$path" | od -An -tx1 | tr -d ' ')" = 7f454c46 ]; then
			out=$(chroot "$clean" "$loader" --list "$path" 2>&1 | grep -E 'not found|cannot open shared object')
			[ -z "$out" ] || { printf 'missing library: %s\n%s\n' "$path" "$out"; bad=1; }
		elif [ -x "$clean$path" ] && [ "$(head -c 2 "$clean$path" | tr -d '\0')" = '#!' ]; then
			read -r first word _ < <(head -n 1 "$clean$path" | cut -c 3- | tr -d '\0')
			case ${first##*/} in env) [ "${word:-}" != -S ] || continue; first=/usr/bin/${word:-} ;; esac
			[ -x "$clean$first" ] || [ -L "$clean$first" ] || { echo "missing program: $path needs $first"; bad=1; }
		fi
	done < <(for name in $(parts "$1"); do awk -F '\t' '$1 == "f" { print $3 }' "$clean/var/lib/emperor/installed/$name/files"; done)
	[ -z "$bad" ] || { echo "Add the packages with these files to depends."; return 1; }
}

# Not every program knows --version, so this is only for information.
# What it leaves running in the background ends with it.
show_programs() {
	local name path out code
	for name in $(parts "$1"); do
		awk -F '\t' '$1 == "f" && $3 ~ "^/usr/bin/" { print $3 }' "$clean/var/lib/emperor/installed/$name/files"
	done | head -n 12 | while read -r path; do
		out=$(env -i HOME=/root TERM=dumb PATH=/usr/bin:/usr/sbin LC_ALL=C \
			unshare --net --pid --fork --kill-child timeout -k 5 10 chroot "$clean" "$path" --version < /dev/null 2>&1 | tr -d '\0' | head -n 1 | cut -c 1-150; exit "${PIPESTATUS[0]}")
		code=$?
		echo "program: $path --version gives $code: $out"
	done
}

# run STEP FUNCTION NAME
run() {
	step=$1
	echo "== $step"
	"$2" "$3"
}

# build NAME builds what the recipe needs first, then the recipe
declare -A state
build() {
	local name=$1 part other code log=$work/$1.log step=start file
	[ -z "${state[$name]:-}" ] || return 0
	state[$name]=running
	if [ -d "$recipes/$name" ] && [ -f "$recipes/$name/version" ] && [ -f "$recipes/$name/release" ]; then
		for part in $(parts "$name"); do
			for other in $(list "$recipes/$part/depends") $(list "$recipes/$part/builddepends"); do
				[ -d "$recipes/$other" ] || continue
				other=$(main_recipe "$other")
				[ "$other" != "$name" ] && [ -f "$recipes/$other/version" ] && [ -f "$recipes/$other/release" ] || continue
				! is_new "$other" || build "$other"
			done
		done
	fi
	echo "::group::$name"
	{
		run "check of the recipe" check_recipe "$name" &&
		run "packages for building" install_needs "$name" &&
		run "sources" fetch_sources "$name" &&
		run "build" build_package "$name" &&
		run "test in a clean system" try_package "$name" &&
		seen= &&
		run "installation for the next recipes" install_built "$name"
		code=$?
		echo "$step" > "$work/step"
		[ "$code" = 0 ]
	} > "$log" 2>&1
	if [ $? = 0 ]; then state[$name]=ok; else state[$name]=failed; fi
	step=$(cat "$work/step")
	{
		echo "status: ${state[$name]}"
		echo "version: $(cat "$recipes/$name/version" 2>/dev/null)-$(cat "$recipes/$name/release" 2>/dev/null)"
		if [ "${state[$name]}" = ok ]; then
			for part in $(parts "$name"); do
				for file in "$root/build/packages/$part-$(cat "$recipes/$name/version")-"[0-9]*.emperor.tar.zst; do
					echo "package: ${file##*/}, $(stat -c %s "$file") bytes, $(grep -c '^f' "$clean/var/lib/emperor/installed/$part/files") files"
				done
			done
			show_programs "$name"
		else
			echo "failed at: $step"
			echo
			tail -n 120 "$log" | cut -c 1-400
		fi
	} > "$results/$name.txt" 2>&1
	cat "$log"
	echo "::endgroup::"
	head -n 3 "$results/$name.txt"
}

install_built() {
	local files
	# shellcheck disable=SC2046
	files=$(packages $(parts "$1") | sort -u)
	# shellcheck disable=SC2086
	emperor --root "$root" --unsigned install $files
}

curl -fsSL --retry 5 -o "$work/index" "$(echo "$server" | sed 's/{channel}/rolling/; s/{arch}/x86_64/')/index" || exit 1
system "$root" filesystem glibc bash coreutils util-linux findutils diffutils grep sed gawk tar gzip bzip2 xz zstd \
	file which curl ca-certificates libcap development > "$work/system.log" 2>&1 || {
	tail -n 40 "$work/system.log"
	exit 1
}
mkdir -p "$root/build/packages" "$root/build/repo"
cp -R "$top/emperor" "$top/installer" "$top/recipes" "$top/desktop" "$top/LICENSE" "$root/build/repo/"

for name; do build "$name"; done
bad=0
mkdir -p "$work/finished"
for name in "${!state[@]}"; do
	[ "${state[$name]}" = ok ] || { bad=1; continue; }
	sed -n 's/^package: \([^,]*\),.*/\1/p' "$results/$name.txt" | while read -r file; do ln -f "$root/build/packages/$file" "$work/finished/"; done
done
(cd "$work/finished" && sha256sum -- *.zst > sums) 2>/dev/null
exit "$bad"
