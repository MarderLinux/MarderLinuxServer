#!/bin/sh
# Copies tested packages from rolling to stable and signs a new stable index.
#
#   promote.sh ROLLING STABLE ARCH PRIVATE_KEY [NAME...]
#
# Named packages bring their dependencies along. Without names, stable gets
# exactly the packages of rolling.
set -eu
umask 022
export LC_ALL=C

tab=$(printf '\t')

die() { printf 'promote: %s\n' "$*" >&2; exit 1; }
checksum() { sha256sum < "$1" | cut -d ' ' -f 1; }

[ $# -ge 4 ] || { echo "usage: promote.sh ROLLING STABLE ARCH PRIVATE_KEY [NAME...]" >&2; exit 1; }
rolling=${1%/} stable=${2%/} arch=$3 key=$4
shift 4
here=$(cd "$(dirname "$0")" && pwd)
check=$here/repo-check.sh
[ -f "$check" ] || die "file not found: $check"
index=$here/emperor-index
[ -f "$index" ] || index=$here/../emperor/emperor-index
[ -f "$index" ] || index=$(command -v emperor-index) || die "emperor-index is missing"
[ -f "$key" ] || die "file not found: $key"
[ -d "$rolling" ] || die "directory not found: $rolling"
[ -n "$stable" ] || die "no directory for stable"
[ ! "$rolling" -ef "$stable" ] || die "rolling and stable are the same directory"

exec 9> "$stable.lock"
flock -n 9 || die "another promotion is running"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp" "$stable.new"' EXIT
trap 'exit 1' HUP INT TERM

# An interrupted run may have stopped between the two renames below
[ -d "$stable" ] || [ ! -d "$stable.old" ] || mv "$stable.old" "$stable"
rm -rf "$stable.new" "$stable.old"

openssl pkey -in "$key" -pubout -out "$tmp/key.pem"
sh "$check" "$rolling" rolling "$arch" "$tmp/key.pem"
sed 1d "$rolling/index" > "$tmp/rolling"
: > "$tmp/stable"
old_time=0
if [ -d "$stable" ]; then
	sh "$check" "$stable" stable "$arch" "$tmp/key.pem"
	sed 1d "$stable/index" > "$tmp/stable"
	read -r _ _ _ _ old_time < "$stable/index"
fi

# Prints for each package of the new stable: source, file, checksum
awk -F "$tab" -v names="$*" '
	function visit(name,    list, count, i) {
		if (name in wanted) return
		if (!(name in dep)) {
			print "promote: not in rolling: " name > "/dev/stderr"
			bad = 1
			return
		}
		wanted[name] = 1
		count = split(dep[name], list, " ")
		for (i = 1; i <= count; i++) if (list[i] != "-") visit(list[i])
	}
	{ entry = $1 "-" $2 "-" $3 ".emperor.tar.zst\t" $4 }
	FILENAME == ARGV[1] { from_rolling[$1] = entry; dep[$1] = $6; next }
	{ from_stable[$1] = entry }
	END {
		count = split(names, list, " ")
		if (count) for (i = 1; i <= count; i++) visit(list[i])
		else for (name in dep) wanted[name] = 1
		if (bad) exit 1
		for (name in wanted) print "rolling\t" from_rolling[name]
		if (count) for (name in from_stable) if (!(name in wanted)) print "stable\t" from_stable[name]
	}' "$tmp/rolling" "$tmp/stable" > "$tmp/unsorted" || die "nothing was changed"
sort "$tmp/unsorted" > "$tmp/plan"

mkdir "$stable.new"
while IFS=$tab read -r from file sum; do
	case $from in rolling) source=$rolling ;; *) source=$stable ;; esac
	if [ "$from" = rolling ] && [ -f "$stable/$file" ] && [ "$(checksum "$stable/$file")" != "$sum" ]; then
		die "$file is in stable with other content, raise its release"
	fi
	cp -p "$source/$file" "$stable.new/$file"
	[ "$(checksum "$stable.new/$file")" = "$sum" ] || die "$file changed while it was copied"
done < "$tmp/plan"

sh "$index" "$stable.new" stable "$arch" "$key"
read -r _ _ _ _ new_time < "$stable.new/index"
[ "$new_time" -gt "$old_time" ] || die "the clock is behind the last stable index"
sh "$check" "$stable.new" stable "$arch" "$tmp/key.pem"

sed 1d "$stable.new/index" > "$tmp/new"
awk -F "$tab" '
	FILENAME == ARGV[1] { old[$1] = $2; next }
	{ now[$1] = 1 }
	!($1 in old) { print "  " $1 " " $2 " (new)"; next }
	old[$1] != $2 { print "  " $1 " " old[$1] " -> " $2 }
	END { for (name in old) if (!(name in now)) print "  " name " (removed)" }
	' "$tmp/stable" "$tmp/new"

sync
[ ! -d "$stable" ] || mv "$stable" "$stable.old"
mv "$stable.new" "$stable"
rm -rf "$stable.old"
echo "$stable is ready to be published."
