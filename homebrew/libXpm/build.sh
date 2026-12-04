#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libXpm"
PKG_DESC="X11 Pixmap Library"
PKG_VER="3.5.17"
PKG_AUTHOR="X.Org Foundation"
PKG_LICENSE="MIT"
PKG_URL="https://xorg.freedesktop.org"
PKG_DEPENDS="libX11 libXt libXext"

build_dependency "libX11"
build_dependency "libXt"
build_dependency "libXext"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://xorg.freedesktop.org/archive/individual/lib/$PKG_NAME-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/src/.libs/libXpm.so.4.11.0 ]; then
		cd repo
		./configure --prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libXpm.so $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libXpm.so.4 $PKG_LIB_DIR/
	cp -P $PREFIX/lib/libXpm.so.4.11.0 $PKG_LIB_DIR/
}

build_header

build

package_init

packaging

package_create
