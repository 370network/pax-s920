#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libSM"
PKG_DESC="X11 Session Management Library"
PKG_VER="1.2.6"
PKG_AUTHOR="X.Org Foundation"
PKG_LICENSE="MIT"
PKG_URL="https://xorg.freedesktop.org"
PKG_DEPENDS="libICE"

build_dependency "libICE"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://xorg.freedesktop.org/archive/individual/lib/$PKG_NAME-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/src/.libs/libSM.so.6.0.1 ]; then
		cd repo
		./configure --prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libSM.so $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libSM.so.6 $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libSM.so.6.0.1 $PKG_LIB_DIR/
}

build_header

build

package_init

packaging

package_create
