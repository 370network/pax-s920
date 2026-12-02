#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libdaemon"
PKG_DESC="Lightweight C library that eases the writing of UNIX daemons"
PKG_VER="0.14"
PKG_AUTHOR="Lennart Poettering"
PKG_LICENSE="LGPL-2.1-or-later"
PKG_URL="https://0pointer.de/lennart/projects/libdaemon/"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O http://0pointer.de/lennart/projects/libdaemon/libdaemon-0.14.tar.gz
	fi
	
	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/libdaemon/.libs/libdaemon.so.0.5.0 ]; then
		cd repo
		#we need to hack around ancient autoconfigure with a forced build, atleast it works on aarch64 now
		ac_cv_build="$BUILD" ac_cv_func_setpgrp_void=yes ./configure --prefix=$PREFIX --host=$HOST --disable-lynx
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libdaemon.so $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libdaemon.so.0 $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libdaemon.so.0.5.0 $PKG_LIB_DIR/
}

build_header

build

package_init

packaging

package_create
