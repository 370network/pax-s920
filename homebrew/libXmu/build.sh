#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libXmu"
PKG_DESC="X11 Miscellaneous Utility Library"
PKG_VER="1.3.1"
PKG_AUTHOR="X.Org Foundation"
PKG_LICENSE="MIT"
PKG_URL="https://xorg.freedesktop.org"
PKG_DEPENDS="libXt libXext libX11"

build_dependency "libXt"
build_dependency "libXext"
build_dependency "libX11"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://xorg.freedesktop.org/archive/individual/lib/$PKG_NAME-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/src/.libs/libXmu.so.6.2.0 ]; then
		cd repo
		./configure --prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libXmu.so $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libXmu.so.6 $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libXmu.so.6.2.0 $PKG_LIB_DIR/
}

build_header

build

package_init

packaging

package_create
