#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libevent"
PKG_DESC="Library that provides asynchronous event notification"
PKG_VER="2.0.22"
PKG_AUTHOR="Azat Khuzhin, Mark Ellzey, Nick Mathewson, Niels Provos et al"
PKG_LICENSE="BSD-3-Clause"
PKG_URL="https://libevent.org"

_build() {
	if [ ! -f $PKG_NAME-$PKG_VER.tar.gz ]; then
		curl -o $PKG_NAME-$PKG_VER.tar.gz -L -O https://github.com/libevent/libevent/releases/download/release-$PKG_VER-stable/libevent-$PKG_VER-stable.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME-$PKG_VER.tar.gz
		mv $PKG_NAME-$PKG_VER-stable repo
	fi

	if [ ! -f repo/.libs/libevent-2.0.so.5.1.9 ]; then
		cd repo
		./configure --prefix=$PREFIX --host=$HOST --disable-openssl --disable-libevent-regress
		make -j$(nproc) install
	fi
}

_packaging() {
	#libevent-2.0.so.5 is already shipped on device, we just need the rest
	cp -P $PREFIX/lib/libevent_core-2.0.so.5.1.9 $PKG_LIB_DIR/libevent_core-2.0.so.5
}

build_header

build

package_init

packaging

package_create
