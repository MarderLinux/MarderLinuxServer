#!/bin/sh
# Checks a local package repository completely.
#
#   repo-check.sh DIRECTORY CHANNEL ARCH PUBLIC_KEY [RECIPES]
#
# With RECIPES, every recipe must also have its current package here.
set -eu
umask 077
export LC_ALL=C

tab=$(printf '\t')

die() { printf 'repo-check: %s\n' "$*" >&2; exit 1; }
problem() { printf 'repo-check: %s\n' "$*" >&2; echo x >> "$tmp/problems"; }
problems() { while IFS= read -r line; do problem "$line"; done; }
value() { sed -n "s/^$1: //p" "$tmp/meta/.emperor/info"; }

[ $# = 4 ] || [ $# = 5 ] ||
	{ echo "usage: repo-check.sh DIRECTORY CHANNEL ARCH PUBLIC_KEY [RECIPES]" >&2; exit 1; }
directory=$1 channel=$2 arch=$3 key=$4 recipes=${5:-}
[ -f "$key" ] || die "file not found: $key"
[ -z "$recipes" ] || [ -d "$recipes" ] || die "directory not found: $recipes"
[ -f "$directory/index" ] && [ -f "$directory/index.sig" ] || die "no signed index in $directory"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
: > "$tmp/problems"
: > "$tmp/files"

openssl pkeyutl -verify -pubin -inkey "$key" -rawin -in "$directory/index" \
	-sigfile "$directory/index.sig" >/dev/null 2>&1 || die "the signature of the index is not valid"
read -r magic format for_channel for_arch time < "$directory/index"
[ "$magic $format" = "emperor-index 1" ] || die "unknown index format"
[ "$for_channel $for_arch" = "$channel $arch" ] ||
	die "the index is for $for_channel $for_arch, expected $channel $arch"
case $time in ''|*[!0-9]*) die "the index has no valid time" ;; esac
[ "$time" -le "$(($(date +%s) + 300))" ] || problem "the index is from the future"

sed 1d "$directory/index" > "$tmp/packages"
[ -s "$tmp/packages" ] || die "the index is empty"
awk -F "$tab" -v arch="$arch" 'NF != 7 || $1 !~ /^[a-z0-9][a-z0-9+._-]*$/ ||
	$2 !~ /^[A-Za-z0-9+._~-]+$/ || ($3 != arch && $3 != "any") ||
	$4 !~ /^[0-9a-f]+$/ || length($4) != 64 || $5 !~ /^[0-9]+$/ || $6 == "" {
		print "damaged line in the index: " $0 > "/dev/stderr"; bad = 1 }
	END { exit bad }' "$tmp/packages" || die "the index is damaged"

awk -F "$tab" '
	{ if ($1 in dep) print $1 " is in the index twice"; dep[$1] = $6 }
	END {
		for (name in dep) {
			count = split(dep[name], list, " ")
			for (i = 1; i <= count; i++)
				if (list[i] != "-" && !(list[i] in dep)) print name " needs " list[i] ", which is missing"
		}
	}' "$tmp/packages" | sort | problems

# Directories and links are leftovers too
{ echo index; echo index.sig
	awk -F "$tab" '{ print $1 "-" $2 "-" $3 ".emperor.tar.zst" }' "$tmp/packages"; } | sort > "$tmp/expected"
find "$directory/" -mindepth 1 -maxdepth 1 -type f -printf '%f\n' | sort > "$tmp/present"
comm -13 "$tmp/expected" "$tmp/present" | sed 's/$/ is not in the index/' | problems
find "$directory/" -mindepth 1 -maxdepth 1 ! -type f -printf '%f is not a file\n' | problems

while IFS=$tab read -r name version package_arch sum size depends about; do
	file=$name-$version-$package_arch.emperor.tar.zst
	path=$directory/$file
	[ -f "$path" ] || { problem "$file is missing"; continue; }
	[ "$(stat -c %s "$path")" = "$size" ] || problem "$file has the wrong size"
	# Only verified archives are unpacked
	[ "$(sha256sum < "$path" | cut -d ' ' -f 1)" = "$sum" ] ||
		{ problem "$file has the wrong checksum"; continue; }

	rm -rf "$tmp/meta"
	mkdir "$tmp/meta"
	zstd -dcq "$path" | tar -xf - -C "$tmp/meta" ./.emperor/info ./.emperor/files 2>/dev/null &&
		[ -f "$tmp/meta/.emperor/info" ] && [ -f "$tmp/meta/.emperor/files" ] ||
		{ problem "$file is not a package"; continue; }
	[ "$(value name) $(value version) $(value arch)" = "$name $version $package_arch" ] ||
		problem "$file contains another package"
	own=$(value depends)
	[ "${own:--}" = "$depends" ] || problem "$file has other dependencies than the index"
	[ "$(value about | tr '\t' ' ')" = "$about" ] || problem "$file has another description than the index"

	zstd -dcq "$path" | tar --quoting-style=literal -tf - |
		sed 's|/$||; s|^\.||; /^$/d; /^\/\.emperor$/d; /^\/\.emperor\//d' | sort > "$tmp/content"
	cut -f 3 "$tmp/meta/.emperor/files" | sort > "$tmp/recorded"
	cmp -s "$tmp/content" "$tmp/recorded" || problem "$file does not contain exactly the files it lists"
	awk -F "$tab" -v name="$name" '{ print name "\t" $1 "\t" $3 }' "$tmp/meta/.emperor/files" >> "$tmp/files"
done < "$tmp/packages"

awk -F "$tab" '
	!($3 in owner) { owner[$3] = $1; type[$3] = $2; next }
	$2 != "d" || type[$3] != "d" { print $3 " belongs to " owner[$3] " and " $1 }
	' "$tmp/files" | problems

if [ -n "$recipes" ]; then
	cut -f 1,2 "$tmp/packages" > "$tmp/versions"
	for dir in "$recipes"/*/; do
		dir=${dir%/}
		name=${dir##*/}
		source=$dir
		[ ! -f "$dir/part-of" ] || source=$recipes/$(cat "$dir/part-of")
		[ -f "$source/version" ] && [ -f "$source/release" ] || { problem "recipe $name is not complete"; continue; }
		wanted=$(cat "$source/arch" 2>/dev/null || echo "$arch")
		[ "$wanted" = "$arch" ] || [ "$wanted" = any ] || continue
		version=$(cat "$source/version")-$(cat "$source/release")
		grep -Fqx -- "$name$tab$version" "$tmp/versions" || problem "$name $version is not in the repository"
	done
	while IFS=$tab read -r name _; do
		[ -d "$recipes/$name" ] || problem "$name has no recipe any more"
	done < "$tmp/versions"
fi

[ ! -s "$tmp/problems" ] || die "$(($(wc -l < "$tmp/problems"))) problems in $directory"
echo "$(($(wc -l < "$tmp/packages"))) packages in $channel for $arch are complete and correct."
