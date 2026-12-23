#!/bin/sh
# Builds the cross toolchain and glibc (stage 1).
#
#   bootstrap/toolchain.sh DIRECTORY
#
# DIRECTORY receives src, work, tools and root. Finished steps are skipped when
# the script runs again. JOBS sets the number of parallel compile jobs.
set -eu

[ $# = 1 ] || { echo "usage: toolchain.sh DIRECTORY" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
top=$(cd "$1" && pwd)
. "$here/functions.sh"
sources=$here/toolchain.sources

layout() {
	mkdir -p "$root/etc" "$root/var" "$root/usr/bin" "$root/usr/lib" "$root/usr/include"
	ln -sfn usr/bin "$root/bin"
	ln -sfn usr/bin "$root/sbin"
	ln -sfn usr/lib "$root/lib"
	ln -sfn usr/lib "$root/lib64"
	ln -sfn bin "$root/usr/sbin"
	ln -sfn lib "$root/usr/lib64"
}

binutils() {
	unpack binutils
	mkdir build
	cd build
	../configure --prefix="$tools" --with-sysroot="$root" --target="$target" \
		--disable-nls --disable-werror --disable-gprofng \
		--enable-new-dtags --enable-default-hash-style=gnu
	make -j"$jobs"
	make install-strip
}

gcc_source() {
	unpack gcc
	for lib in gmp mpfr mpc; do
		mkdir "$lib"
		tar -xf "$top/src/"$lib-[0-9]*.tar.* -C "$lib" --strip-components=1
	done
	sed -i '/m64=/s/lib64/lib/' gcc/config/i386/t-linux64
}

gcc_first() {
	gcc_source
	mkdir build
	cd build
	../configure --prefix="$tools" --with-sysroot="$root" --target="$target" \
		--with-glibc-version=2.44 --with-newlib --without-headers \
		--enable-default-pie --enable-default-ssp --enable-languages=c,c++ \
		--disable-nls --disable-shared --disable-multilib --disable-threads \
		--disable-libatomic --disable-libgomp --disable-libquadmath \
		--disable-libssp --disable-libvtv --disable-libstdcxx --without-isl
	make -j"$jobs"
	make install-strip
	cd ..
	cat gcc/limitx.h gcc/glimits.h gcc/limity.h > \
		"$(dirname "$("$target-gcc" -print-libgcc-file-name)")/include/limits.h"
}

linux_headers() {
	unpack linux
	make headers
	find usr/include -type f ! -name '*.h' -delete
	cp -R usr/include/. "$root/usr/include/"
}

glibc() {
	unpack glibc
	mkdir build
	cd build
	echo "rootsbindir=/usr/bin" > configparms
	../configure --prefix=/usr --host="$target" --build="$(../scripts/config.guess)" \
		--with-headers="$root/usr/include" --enable-kernel=5.10 \
		--sbindir=/usr/bin --libdir=/usr/lib --libexecdir=/usr/lib \
		--disable-nscd --disable-werror --enable-stack-protector=strong \
		libc_cv_slibdir=/usr/lib
	make -j"$jobs"
	make DESTDIR="$root" install
	sed -i '/RTLDLIST=/s@/usr@@g' "$root/usr/bin/ldd"
}

libstdcxx() {
	rm -rf "$top/work/gcc/build-libstdcxx"
	mkdir "$top/work/gcc/build-libstdcxx"
	cd "$top/work/gcc/build-libstdcxx"
	../libstdc++-v3/configure --host="$target" --build="$(../config.guess)" \
		--prefix=/usr --libdir=/usr/lib --disable-multilib --disable-nls \
		--disable-libstdcxx-pch \
		--with-gxx-include-dir="/../tools/$target/include/c++/16.2.0"
	make -j"$jobs"
	make DESTDIR="$root" install
	rm -f "$root"/usr/lib/lib*.la
}

check() {
	cd "$top/work"
	printf '#include <stdio.h>\nint main(void) { puts("ok"); return 0; }\n' > check.c
	printf '#include <iostream>\nint main() { std::cout << "ok" << std::endl; }\n' > check.cc
	"$target-gcc" check.c -o check-c
	"$target-g++" check.cc -o check-cxx
	"$target-readelf" -l check-c | grep 'interpreter: /lib64/ld-linux-x86-64.so.2'
	for f in check-c check-cxx; do
		[ "$("$root/lib64/ld-linux-x86-64.so.2" --library-path "$root/usr/lib" "./$f")" = ok ]
	done
}

fetch
for s in layout binutils gcc_first linux_headers glibc libstdcxx check; do
	step "$s"
done
echo "toolchain ready in $top"
