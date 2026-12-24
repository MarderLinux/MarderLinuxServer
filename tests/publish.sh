#!/bin/sh
# Tests promote.sh and repo-check.sh with some packages of a real repository.
#
#   tests/publish.sh REPOSITORY
#
# REPOSITORY is only read. The test signs its copies with a key of its own.
set -u

[ $# = 1 ] && [ -f "$1/index" ] || { echo "usage: publish.sh REPOSITORY" >&2; exit 1; }
top=$(cd "$(dirname "$0")/.." && pwd)
repo=$(cd "$1" && pwd)
dir=$(mktemp -d "${TMPDIR:-/var/tmp}/marder-publish.XXXXXX") || exit 1
trap 'rm -rf "$dir"' EXIT
trap 'exit 1' HUP INT TERM
cd "$dir" || exit 1
mkdir rolling
openssl genpkey -algorithm ed25519 -out key.pem 2>/dev/null &&
	openssl pkey -in key.pem -pubout -out public.pem || exit 1
for name in filesystem linux-headers glibc zlib bzip2; do
	cp "$repo/$name"-[0-9]*.emperor.tar.zst rolling/ || exit 1
done

passed=0
failed=0
result() {
	if [ "$1" = 0 ]; then passed=$((passed + 1)); echo "ok      $2"
	else failed=$((failed + 1)); echo "FAILED  $2"; sed 's/^/        /' out; fi
}
ok() { text=$1; shift; "$@" > out 2>&1; result $? "$text"; }
no() { text=$1; shift; if "$@" > out 2>&1; then result 1 "$text"; else result 0 "$text"; fi; }
index() { sh "$top/emperor/emperor-index" "$1" "$1" x86_64 key.pem; }
check() { sh "$top/publish/repo-check.sh" "$1" "$1" x86_64 public.pem; }
promote() { sh "$top/publish/promote.sh" rolling stable x86_64 key.pem "$@"; }
has() { [ -f "$1/$(cd rolling && ls "$2"-[0-9]*)" ]; }

no "without an index nothing is promoted" promote
ok "sign rolling" index rolling
ok "rolling is correct" check rolling
no "an unknown package is refused" promote nothing
no "a refusal leaves no stable" [ -e stable ]
ok "promote one package" promote zlib
ok "stable is correct" check stable
ok "it is in stable" has stable zlib
ok "its dependency came along" has stable glibc
no "other packages are not in stable" has stable bzip2
sleep 1
ok "promote everything" promote
ok "stable is still correct" check stable
ok "all packages are in stable" has stable bzip2
ok "nothing is left over" [ ! -e stable.new -a ! -e stable.old ]

before=$(cat stable/index stable/index.sig | sha256sum)
file=$(ls rolling/zlib-[0-9]*)
cp "$file" keep
printf x >> "$file"
no "a damaged package is found" check rolling
no "a damaged package is not promoted" promote
mv keep "$file"
cp "$file" rolling/extra-1-1-x86_64.emperor.tar.zst
no "a file outside the index is found" check rolling
rm rolling/extra-1-1-x86_64.emperor.tar.zst
file=$(ls rolling/glibc-[0-9]*)
mv "$file" keep
no "a missing package is found" check rolling
mv keep "$file"
cp rolling/index keep
sed '$d' keep > rolling/index
no "a changed index is refused" check rolling
no "a changed index is not promoted" promote
mv keep rolling/index
ok "rolling is correct again" check rolling
ok "stable did not change" [ "$before" = "$(cat stable/index stable/index.sig | sha256sum)" ]

echo "$passed passed, $failed failed"
[ "$failed" = 0 ]
