#!/usr/bin/bash
# Runs inside the temporary system and adds the tools that recipes need.
set -eu
mkdir -p /build/done /build/log /build/work

unpack() {
	rm -rf "/build/work/$1"
	mkdir "/build/work/$1"
	tar -xf /build/src/"$1"-[0-9]*.tar.* -C "/build/work/$1" --strip-components=1 --no-same-owner
	cd "/build/work/$1"
}

usual() {
	name=$1
	shift
	unpack "$name"
	./configure --prefix=/usr --sbindir=/usr/bin --libdir=/usr/lib "$@"
	make -j"$JOBS"
	make install
}

gettext() {
	unpack gettext
	./configure --prefix=/usr --disable-shared
	make -j"$JOBS"
	cp gettext-tools/src/{msgfmt,msgmerge,xgettext} /usr/bin
}

bison() { usual bison; }
zlib() {
	unpack zlib
	./configure --prefix=/usr --libdir=/usr/lib
	make -j"$JOBS"
	make install
}

bzip2() {
	unpack bzip2
	make -j"$JOBS" CFLAGS="-O2 -fPIC -D_FILE_OFFSET_BITS=64"
	make PREFIX=/usr install
}

perl() {
	unpack perl
	sh Configure -des -Dprefix=/usr -Dvendorprefix=/usr -Duseshrplib \
		-Dprivlib=/usr/lib/perl5/core_perl -Darchlib=/usr/lib/perl5/core_perl \
		-Dsitelib=/usr/lib/perl5/site_perl -Dsitearch=/usr/lib/perl5/site_perl \
		-Dvendorlib=/usr/lib/perl5/vendor_perl -Dvendorarch=/usr/lib/perl5/vendor_perl
	make -j"$JOBS"
	make install
}

libffi() { usual libffi --disable-static --with-gcc-arch=x86-64; }
expat() { usual expat --disable-static --without-docbook; }

openssl() {
	unpack openssl
	./config --prefix=/usr --openssldir=/etc/ssl --libdir=lib shared zlib-dynamic no-tests
	make -j"$JOBS"
	make install_sw install_ssldirs
}

python() {
	unpack Python
	./configure --prefix=/usr --enable-shared --without-static-libpython --with-system-expat \
		--with-ensurepip=no
	make -j"$JOBS"
	make install
}

texinfo() { usual texinfo; }
flex() { usual flex --disable-static; ln -sf flex /usr/bin/lex; }

pkgconf() {
	usual pkgconf --disable-static
	ln -sf pkgconf /usr/bin/pkg-config
}

util_linux() {
	unpack util-linux
	mkdir -p /var/lib/hwclock
	./configure --prefix=/usr --bindir=/usr/bin --sbindir=/usr/bin --libdir=/usr/lib \
		--runstatedir=/run --disable-chfn-chsh --disable-login --disable-nologin \
		--disable-su --disable-setpriv --disable-runuser --disable-pylibmount \
		--disable-static --disable-liblastlog2 --without-python --disable-makeinstall-chown \
		ADJTIME_PATH=/var/lib/hwclock/adjtime
	make -j"$JOBS"
	make install
}

curl() {
	usual curl --disable-static --with-openssl --without-libpsl --without-libidn2 \
		--with-ca-path=/etc/ssl/certs --disable-manual
}

for s in gettext bison zlib bzip2 perl libffi expat openssl python texinfo flex pkgconf util_linux curl; do
	[ ! -f "/build/done/$s" ] || continue
	echo "$s"
	set +e
	( set -e; "$s" ) > "/build/log/$s.log" 2>&1
	status=$?
	set -e
	if [ $status != 0 ]; then
		tail -n 25 "/build/log/$s.log"
		echo "error: $s failed, see /build/log/$s.log"
		exit 1
	fi
	touch "/build/done/$s"
done
find /usr/lib -name '*.la' -delete
