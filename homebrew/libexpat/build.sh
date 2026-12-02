#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libexpat"
PKG_DESC="Stream-oriented XML parser library written in C"
PKG_VER="2.11.0"
PKG_AUTHOR="Expat development team"
PKG_LICENSE="MIT"
PKG_URL="https://libexpat.github.io"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/libexpat/libexpat/releases/download/R_2_11_0/expat-$PKG_VER.tar.gz
	fi
	
	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv expat-$PKG_VER repo
	fi

	if [ ! -f repo/lib/.libs/libexpat.so.1.14.0 ]; then
		cd repo
		CPPFLAGS="-DXML_POOR_ENTROPY $CPPFLAGS" ./configure --prefix=$PREFIX --host=$HOST --without-docbook --without-examples --without-tests --without-xmlwf
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libexpat.so $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libexpat.so.1 $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libexpat.so.1.14.0 $PKG_LIB_DIR/
}

build_header

build

package_init

packaging

package_create
