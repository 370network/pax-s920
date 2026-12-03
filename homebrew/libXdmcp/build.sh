#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libXdmcp"
PKG_DESC="Library implementing the X Display Manager Control Protocol"
PKG_VER="1.1.5"
PKG_AUTHOR="X.Org Foundation"
PKG_LICENSE="MIT"
PKG_URL="https://xorg.freedesktop.org"

build_dependency "xorgproto"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://xorg.freedesktop.org/archive/individual/lib/$PKG_NAME-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/.libs/libXdmcp.so.6.0.0 ]; then
		cd repo
		./configure --prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libXdmcp.so $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libXdmcp.so.6 $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libXdmcp.so.6.0.0 $PKG_LIB_DIR/
}

build_header

build

package_init

packaging

package_create
