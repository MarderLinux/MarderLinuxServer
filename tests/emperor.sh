#!/bin/sh
# Tests emperor in a temporary directory. Needs root, nothing outside changes.
set -u
top=$(cd "$(dirname "$0")/.." && pwd)
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
root=$dir/root
repo=$dir/repo
passed=0
failed=0
export SOURCES="$dir/sources" WORK="$dir/work" JOBS=1

e() { sh "$top/emperor/emperor" --root "$root" -y "$@" > "$dir/out" 2>&1 < /dev/null; }

result() {
	if [ "$1" = 0 ]; then passed=$((passed + 1)); echo "ok      $2"
	else failed=$((failed + 1)); echo "FAILED  $2"; sed 's/^/        /' "$dir/out"; fi
}
ok() { text=$1; shift; "$@"; result $? "$text"; }
no() { text=$1; shift; if "$@"; then result 1 "$text"; else result 0 "$text"; fi; }
says() { grep -q -- "$1" "$dir/out"; }

# recipe NAME VERSION DEPENDS, the build script comes from standard input
recipe() {
	mkdir -p "$dir/recipes/$1"
	echo "$2" > "$dir/recipes/$1/version"
	echo 1 > "$dir/recipes/$1/release"
	echo "Test package $1" > "$dir/recipes/$1/about"
	printf '%s\n' $3 > "$dir/recipes/$1/depends"
	cat > "$dir/recipes/$1/build"
}
build() { sh "$top/emperor/moth-build" "$dir/recipes/$1" "$repo" > "$dir/out" 2>&1; }
index() { sh "$top/emperor/moth-index" "$repo" "${1:-rolling}" "$(uname -m)" "${2:-$dir/key}" > "$dir/out" 2>&1; }

mkdir -p "$repo" "$root/etc/emperor/keys"
openssl genpkey -algorithm ed25519 -out "$dir/key" 2>/dev/null
openssl genpkey -algorithm ed25519 -out "$dir/other" 2>/dev/null
openssl pkey -in "$dir/key" -pubout -out "$root/etc/emperor/keys/test.pem"
printf 'channel=rolling\nserver=file://%s\n' "$repo" > "$root/etc/emperor/emperor.conf"

recipe base 1.0 "" <<'EOF'
mkdir -p "$1/usr/bin" "$1/etc"
echo base > "$1/usr/bin/base"
EOF
touch "$dir/recipes/base/essential"
recipe lib 1.0 base <<'EOF'
mkdir -p "$1/usr/lib/lib"
echo one > "$1/usr/lib/lib/data"
echo old > "$1/usr/lib/lib/old file"
ln -s data "$1/usr/lib/lib/link"
EOF
recipe app 1.0 lib <<'EOF'
mkdir -p "$1/usr/bin" "$1/etc/app" "$1/usr/share/app/private"
echo app > "$1/usr/bin/app"
chmod 4755 "$1/usr/bin/app"
chmod 700 "$1/usr/share/app/private"
echo 1 > "$1/etc/app/a.conf"
echo 1 > "$1/etc/app/b.conf"
ln -s one "$1/etc/app/link"
EOF
recipe clash 1.0 "" <<'EOF'
mkdir -p "$1/usr/bin"
echo clash > "$1/usr/bin/app"
EOF
recipe broken 1.0 missing <<'EOF'
mkdir -p "$1/usr/bin"
echo broken > "$1/usr/bin/broken"
EOF
recipe wrong 1.0 "" <<'EOF'
mkdir -p "$1/lib"
echo wrong > "$1/lib/wrong"
EOF

ok "list on an empty system" e list
for p in base lib app clash broken; do ok "build $p" build $p; done
no "build refuses files in /lib" build wrong
first=$(sha256sum "$repo"/app-*.zst)
build app
ok "building twice gives the same package" [ "$first" = "$(sha256sum "$repo"/app-*.zst)" ]
ok "write the index" index
if sh "$top/emperor/moth-index" "$repo" rolling other "$dir/key" > "$dir/out" 2>&1; then r=1; else r=0; fi
result $r "an empty index is refused"

no "upgrade before update" e upgrade
ok "update" e update
index rolling "$dir/other"
no "index with an unknown key is refused" e update
index stable
no "index of another channel is refused" e update
index
cp "$repo/index" "$dir/index.old"; cp "$repo/index.sig" "$dir/index.old.sig"
sleep 1; index; e update
cp "$dir/index.old" "$repo/index"; cp "$dir/index.old.sig" "$repo/index.sig"
no "older index is refused" e update
echo "x" >> "$repo/index"
no "changed index is refused" e update
recipe whole 2.0 half <<'EOF'
mkdir -p "$1/usr/bin" "$1/usr/lib"
echo whole > "$1/usr/bin/whole"
echo half > "$1/usr/lib/libhalf.so.1"
echo odd > "$1/usr/lib/odd\\x2dname"
EOF
mkdir "$dir/recipes/half"
echo whole > "$dir/recipes/half/part-of"
echo "Part of whole" > "$dir/recipes/half/about"
echo 'usr/lib/lib*.so.*' > "$dir/recipes/half/paths"
ok "build a package with a part" build whole
no "a part cannot be built alone" build half
index; e update
ok "install a package with its part" e install whole
ok "part is installed" [ "$(cat "$root/usr/lib/libhalf.so.1")" = half ]
ok "backslash in a file name" e check whole
e files whole
ok "backslash is listed" says "odd"
no "file is only in the part" says libhalf
ok "remove both" e remove whole half

no "unknown package" e install nothing
ok "search on an empty system" e search "package lib"
ok "install the first package" e install clash
ok "install shows the version" says "clash 1.0-1"
ok "remove the only package" e remove clash
ok "the only package is gone" [ ! -e "$root/usr/bin/app" ]
no "missing dependency" e install broken
ok "missing dependency is named" says "missing (needed by broken)"
ok "install with dependencies" e install app
ok "dependency is installed" [ -f "$root/usr/lib/lib/data" ]
ok "link is installed" [ "$(readlink "$root/usr/lib/lib/link")" = data ]
ok "special rights are kept" [ "$(stat -c %a "$root/usr/bin/app")" = 4755 ]
ok "directory rights are kept" [ "$(stat -c %a "$root/usr/share/app/private")" = 700 ]
ok "no leftovers in the root" [ ! -e "$root/.moth" ]
ok "stage is empty" [ ! -e "$root/usr/.emperor" ]
ok "check finds no change" e check
ok "install again does nothing" e install app
ok "install again says so" says "Already installed"
e list
ok "list marks dependencies" says "lib 1.0-1 (dependency)"
ok "owns" e owns /usr/bin/app
ok "owns names the package" says "^app$"
no "owns with a foreign file" e owns /usr/bin/none
e files app
ok "files" says "^/etc/app/a.conf$"
ok "search" e search "PACKAGE LIB"
no "search without result" e search xyz
ok "info" e info app
no "info of an unknown package" e info nothing

no "conflict is refused" e install clash
ok "conflict names both packages" says "belongs to app and clash"
ok "file is unchanged after a conflict" grep -q app "$root/usr/bin/app"

echo mine > "$root/etc/app/a.conf"
ln -sfn mine "$root/etc/app/link"
recipe lib 1.1 base <<'EOF'
mkdir -p "$1/usr/lib/lib"
echo two > "$1/usr/lib/lib/data"
EOF
recipe app 1.1 lib <<'EOF'
mkdir -p "$1/usr/bin" "$1/etc/app" "$1/usr/lib/lib"
echo app2 > "$1/usr/bin/app"
echo 2 > "$1/etc/app/a.conf"
echo 2 > "$1/etc/app/b.conf"
ln -s two "$1/etc/app/link"
echo moved > "$1/usr/lib/lib/old file"
EOF
build lib; build app; index
ok "update shows upgrades" e update
ok "number of upgrades" says "2 packages can be upgraded"
ok "upgrade" e upgrade
ok "new content" [ "$(cat "$root/usr/lib/lib/data")" = two ]
ok "file can move to another package" [ "$(cat "$root/usr/lib/lib/old file")" = moved ]
ok "old link is gone" [ ! -L "$root/usr/lib/lib/link" ]
ok "old directory is gone" [ ! -d "$root/usr/share/app" ]
ok "changed setting is kept" [ "$(cat "$root/etc/app/a.conf")" = mine ]
ok "new setting is next to it" [ "$(cat "$root/etc/app/a.conf.new")" = 2 ]
ok "changed link is kept" [ "$(readlink "$root/etc/app/link")" = mine ]
ok "new link is next to it" [ "$(readlink "$root/etc/app/link.new")" = two ]
ok "unchanged setting is updated" [ "$(cat "$root/etc/app/b.conf")" = 2 ]
ok "nothing left to upgrade" e upgrade
no "check reports the changed setting" e check app
ok "check names the file" says "changed /etc/app/a.conf"

mkdir -p "$root/boot/moth" "$root/boot/loader/entries"; echo old > "$root/boot/moth/linux.efi"
printf 'title Moth\nlinux /moth/linux.efi\n' > "$root/boot/loader/entries/moth.conf"
recipe kernel 1.0 "" <<'EOF'
mkdir -p "$1/usr/lib/modules/1.0/kernel"
echo new > "$1/usr/lib/modules/1.0/vmlinuz"
EOF
build kernel; index; e update
ok "install a kernel" e install kernel
ok "the new kernel is started" [ "$(cat "$root/boot/moth/linux.efi")" = new ]
ok "the old kernel is kept" [ "$(cat "$root/boot/moth/previous.efi")" = old ]
ok "the old kernel is in the menu" grep -q '^linux /moth/previous.efi' "$root/boot/loader/entries/moth-previous.conf"

no "essential package stays" e remove base
no "needed package stays" e remove lib
ok "remove" e remove app
ok "program is gone" [ ! -e "$root/usr/bin/app" ]
ok "changed setting survives" [ "$(cat "$root/etc/app/a.conf")" = mine ]
ok "autoremove" e autoremove
ok "unused dependency is gone" [ ! -e "$root/usr/lib/lib" ]
ok "essential package survives autoremove" [ -f "$root/usr/bin/base" ]

echo foreign > "$root/usr/bin/app"
no "foreign file is not replaced" e install app
ok "foreign file is unchanged" [ "$(cat "$root/usr/bin/app")" = foreign ]
ok "foreign file is replaced on request" e --overwrite install app
ok "setting from before is kept" [ "$(cat "$root/etc/app/a.conf")" = mine ]

e remove app
mkdir -p "$root/var/lib/emperor/pending/app"
zstd -dcq "$repo"/app-1.1-*.zst | tar -xOf - ./.moth/files > "$root/var/lib/emperor/pending/app/files"
echo half > "$root/usr/bin/app"
ok "interrupted installation can be repeated" e install app
ok "interrupted installation is complete" [ "$(cat "$root/usr/bin/app")" = app2 ]

mkdir -p "$root/var/lib/emperor/pending/app" "$root/usr/share/later"
printf "f\t0\t/usr/share/later/file\nd\t755\t/usr/share/later\n" > "$root/var/lib/emperor/pending/app/files"
echo later > "$root/usr/share/later/file"
ok "remove after an interrupted upgrade" e remove app
ok "files of the interrupted upgrade are gone" [ ! -e "$root/usr/share/later" ]
ok "its record is gone" [ ! -e "$root/var/lib/emperor/pending/app" ]

printf "#!/bin/sh\necho run >> /ran\n" > "$root/usr/bin/ldconfig"
chmod 755 "$root/usr/bin/ldconfig"
mkdir -p "$root/bin"; cp /bin/busybox "$root/bin/sh"; cp -R /lib "$root/lib"
echo /usr/lib/libx.so.1 > "$root/var/lib/emperor/changed"
e install base
ok "work left by an interruption is done" [ -s "$root/ran" ]
ok "and only once" [ ! -e "$root/var/lib/emperor/changed" ]
ln -s "$dir/outside" "$root/usr/share/app"; mkdir "$dir/outside"
recipe outside 1.0 "" <<'EOF'
mkdir -p "$1/usr/share/app"
echo out > "$1/usr/share/app/file"
EOF
build outside; index; e update
no "link out of the root is refused" e install outside
ok "nothing is written outside" [ ! -e "$dir/outside/file" ]
rm -f "$root/usr/share/app"
e install app

e remove app; e clean
file=$(ls "$repo"/app-1.1-*.zst)
cp "$file" "$dir/good"; echo x >> "$file"
no "package with a wrong checksum is refused" e install app
ok "nothing is installed from it" [ ! -e "$root/usr/bin/app" ]
cp "$dir/good" "$file"
mkdir "$dir/local"; cp "$file" "$dir/local/"
no "local file needs --unsigned" e install "$dir/local/${file##*/}"
ok "local file with --unsigned" e --unsigned install "$dir/local/${file##*/}"

index stable
ok "change the channel" e channel stable
ok "update from the other channel" e update
no "unknown channel" e channel other
if sh "$top/emperor/emperor" --root "$root" remove app > "$dir/out" 2>&1 < /dev/null; then r=1; else r=0; fi
result $r "no answer means no"
ok "package is still there" [ -f "$root/usr/bin/app" ]
( exec 9> "$root/var/lib/emperor/lock"; flock -n 9; e remove app ); r=$?
ok "second emperor has to wait" [ "$r" != 0 ]

echo "$passed passed, $failed failed"
[ "$failed" = 0 ]
