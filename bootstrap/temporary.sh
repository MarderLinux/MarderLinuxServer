#!/bin/sh
# Builds the temporary system with the cross toolchain (stage 2).
#
#   bootstrap/temporary.sh DIRECTORY
#
# DIRECTORY is the one that toolchain.sh has filled. Needs root for the part
# that runs inside the new system.
set -eu

[ $# = 1 ] || { echo "usage: temporary.sh DIRECTORY" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
top=$(cd "$1" && pwd)
. "$here/functions.sh"
sources=$here/temporary.sources

build=$(gcc -dumpmachine)

# cross NAME OPTIONS...: the usual configure, make, make install
cross() {
	name=$1
	shift
	unpack "$name"
	./configure --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --host="$target" \
		--build="$build" --disable-nls "$@"
	make -j"$jobs"
	make DESTDIR="$root" install
}

t_m4() { cross m4; }

t_ncurses() {
	unpack ncurses
	mkdir native
	( cd native && ../configure --prefix="$tools" AWK=gawk && make -C include &&
		make -C progs tic && install progs/tic "$tools/bin" )
	./configure --prefix=/usr --host="$target" --build="$build" --mandir=/usr/share/man \
		--with-shared --without-normal --with-cxx-shared --without-debug --without-ada \
		--disable-stripping --libdir=/usr/lib AWK=gawk
	make -j"$jobs"
	make DESTDIR="$root" install
	ln -sf libncursesw.so "$root/usr/lib/libncurses.so"
	sed -e 's/^#if.*XOPEN.*$/#if 1/' -i "$root/usr/include/curses.h"
}

t_bash() {
	cross bash --without-bash-malloc
	ln -sf bash "$root/usr/bin/sh"
}

t_coreutils() { cross coreutils --enable-install-program=hostname --enable-no-install-program=kill,uptime; }
t_diffutils() { cross diffutils gl_cv_func_strcasecmp_works=y; }

t_file() {
	unpack file
	mkdir native
	( cd native && ../configure --disable-bzlib --disable-libseccomp --disable-xzlib \
		--disable-zlib && make -j"$jobs" )
	./configure --prefix=/usr --libdir=/usr/lib --host="$target" --build="$build"
	make -j"$jobs" FILE_COMPILE="$PWD/native/src/file"
	make DESTDIR="$root" install
}

t_findutils() { cross findutils --localstatedir=/var/lib/locate; }
t_gawk() { cross gawk; }
t_grep() { cross grep; }
t_gzip() { cross gzip; }
t_make() { cross make --without-guile; }
t_patch() { cross patch; }
t_sed() { cross sed; }
t_tar() { cross tar; }
t_xz() { cross xz --disable-static; }

t_zstd() {
	unpack zstd
	make -j"$jobs" CC="$target-gcc" AR="$target-ar" prefix=/usr lib-release zstd-release
	make CC="$target-gcc" AR="$target-ar" prefix=/usr DESTDIR="$root" install
}

t_binutils() {
	unpack binutils
	sed '6031s/$add_dir//' -i ltmain.sh
	mkdir build
	cd build
	../configure --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib --build="$build" \
		--host="$target" --disable-nls --enable-shared --disable-gprofng --disable-werror \
		--enable-64-bit-bfd --enable-new-dtags --enable-default-hash-style=gnu
	make -j"$jobs"
	make DESTDIR="$root" install
	rm -f "$root"/usr/lib/lib*.la
}

t_gcc() {
	unpack gcc
	for lib in gmp mpfr mpc; do
		mkdir "$lib"
		tar -xf "$top/src/"$lib-[0-9]*.tar.* -C "$lib" --strip-components=1
	done
	sed -i '/m64=/s/lib64/lib/' gcc/config/i386/t-linux64
	sed '/thread_header =/s/@.*@/gthr-posix.h/' \
		-i libgcc/Makefile.in libstdc++-v3/include/Makefile.in
	mkdir build
	cd build
	../configure --build="$build" --host="$target" --target="$target" --prefix=/usr \
		--libdir=/usr/lib --with-build-sysroot="$root" --enable-default-pie \
		--enable-default-ssp --disable-nls --disable-multilib --disable-libatomic \
		--disable-libgomp --disable-libquadmath --disable-libsanitizer --disable-libssp \
		--disable-libvtv --enable-languages=c,c++ --without-isl \
		LDFLAGS_FOR_TARGET="-L$PWD/$target/libgcc"
	make -j"$jobs"
	make DESTDIR="$root" install
	ln -sf gcc "$root/usr/bin/cc"
}

prepare() {
	mkdir -p "$root/dev" "$root/proc" "$root/sys" "$root/run" "$root/root" "$root/tmp" \
		"$root/var/tmp" "$root/var/lib" "$root/var/cache" "$root/var/log" \
		"$root/etc" "$root/home" "$root/build"
	chmod 1777 "$root/tmp" "$root/var/tmp"
	ln -sfn /run "$root/var/run"
	ln -sfn /proc/self/mounts "$root/etc/mtab"
	printf 'root:x:0:0:root:/root:/usr/bin/bash\nnobody:x:65534:65534:Nobody:/:/usr/bin/false\n' > "$root/etc/passwd"
	printf 'root:x:0:\ntty:x:5:\nnogroup:x:65534:\n' > "$root/etc/group"
	echo '127.0.0.1 localhost' > "$root/etc/hosts"
	mkdir -p "$root/build/src"
	for name in $inner; do cp "$top/src/$name"-[0-9]*.tar.* "$root/build/src/"; done
	cp "$here/inside.sh" "$root/build/"
}

inner="gettext bison perl Python texinfo util-linux zlib libffi expat openssl flex pkgconf bzip2 curl"

inside() {
	trap leave EXIT
	for dir in dev proc sys; do
		mountpoint -q "$root/$dir" || mount --bind "/$dir" "$root/$dir"
	done
	result=0
	chroot "$root" /usr/bin/env -i HOME=/root TERM=dumb PATH=/usr/bin LC_ALL=C JOBS="$jobs" \
		/usr/bin/bash /build/inside.sh || result=1
	leave
	return $result
}

leave() {
	for dir in dev proc sys; do
		! mountpoint -q "$root/$dir" || umount "$root/$dir"
	done
}
trap 'exit 1' HUP INT TERM

fetch
for s in t_m4 t_ncurses t_bash t_coreutils t_diffutils t_file t_findutils t_gawk t_grep \
	t_gzip t_make t_patch t_sed t_tar t_xz t_zstd t_binutils t_gcc prepare inside; do
	step "$s"
done
echo "temporary system ready in $root"
