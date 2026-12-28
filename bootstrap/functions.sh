# Shared by the bootstrap scripts. Expects $top and $sources.
jobs=${JOBS:-$(nproc)}
target=${TARGET:-x86_64-moth-linux-gnu}
root=$top/root
tools=$top/tools
export PATH="$tools/bin:$PATH" LC_ALL=C CONFIG_SITE=/dev/null
unset CFLAGS CXXFLAGS CPPFLAGS LDFLAGS
mkdir -p "$top/src" "$top/work" "$top/log" "$top/done" "$tools"

fetch() {
	while read -r sum url; do
		file=$top/src/${url##*/}
		[ -f "$file" ] || { curl -fsSL --retry 3 -o "$file.part" "$url" && mv "$file.part" "$file"; }
		echo "$sum  $file" | sha256sum -c - >/dev/null || {
			echo "error: wrong checksum: $file" >&2
			exit 1
		}
	done < "$sources"
}

unpack() {
	rm -rf "$top/work/$1"
	mkdir -p "$top/work/$1"
	tar -xf "$top/src/"$1-[0-9]*.tar.* -C "$top/work/$1" --strip-components=1
	cd "$top/work/$1"
}

step() {
	[ -f "$top/done/$1" ] && return
	echo "$(date +%H:%M) $1"
	start=$(date +%s)
	set +e
	( set -e; "$1" ) > "$top/log/$1.log" 2>&1
	status=$?
	set -e
	if [ $status != 0 ]; then
		echo "error: $1 failed, see $top/log/$1.log" >&2
		tail -n 25 "$top/log/$1.log" >&2
		exit 1
	fi
	echo "$(date +%H:%M) $1 finished after $(($(date +%s) - start)) s"
	touch "$top/done/$1"
}
