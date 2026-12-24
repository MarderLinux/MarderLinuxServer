#!/bin/bash
# Tests the completion for bash with a small database: tests/completion.bash
here=$(cd "$(dirname "$0")/.." && pwd); t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
mkdir -p "$t/db/installed/bash" "$t/db/installed/nano" "$t/dir"
printf 'emperor-index 1 rolling x86_64 1\nnano\t1-1\nnginx\t1-1\nvim\t1-1\n' > "$t/db/index"
touch "$t/dir/x.emperor.tar.zst" "$t/dir/x.txt"
# shellcheck disable=SC1090
source <(sed "s|/var/lib/emperor|$t/db|" "$here/emperor/completion/emperor.bash")
passed=0 failed=0
# is EXPECTED WORD...: what the last word can become
is() {
	local want=$1 got; shift
	COMP_WORDS=(emperor "$@") COMP_CWORD=$# COMPREPLY=()
	_emperor
	got=$(printf '%s\n' "${COMPREPLY[@]}" | sort | xargs)
	if [ "$got" = "$want" ]; then passed=$((passed + 1)); else failed=$((failed + 1)); echo "FAILED  $*: $got, expected: $want"; fi
}
is "update upgrade" up
is "nano nginx" install n
is "bash nano" remove ""
is "bash nano nginx vim" info ""
is "nano" --yes check n
is "--unsigned" --un
is "info install" --root "$t/db" in
is "$t/dir/x.emperor.tar.zst" install "$t/dir/x"
is "$t/dir/x.emperor.tar.zst $t/dir/x.txt" owns "$t/dir/x"
echo "$passed passed, $failed failed"
[ "$failed" = 0 ]
