#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libXaw"
PKG_DESC="X Athena Widgets Library"
PKG_VER="1.0.16"
PKG_AUTHOR="X.Org Foundation"
PKG_LICENSE="MIT"
PKG_URL="https://xorg.freedesktop.org"
PKG_DEPENDS="libX11 libXt libXmu libXext libXpm"

build_dependency "libX11"
build_dependency "libXt"
build_dependency "libXmu"
build_dependency "libXext"
build_dependency "libXpm"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://xorg.freedesktop.org/archive/individual/lib/$PKG_NAME-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/src/.libs/libXaw7.so.7.0.0 ]; then
		cd repo
		./configure --prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libXaw7.so $PKG_LIB_DIR/libXaw.so
	cp -P $PREFIX/lib/libXaw7.so.7 $PKG_LIB_DIR/libXaw.so.7
	cp -P $PREFIX/lib/libXaw7.so.7.0.0 $PKG_LIB_DIR/libXaw.so.7.0.0
}

build_header

build

package_init

packaging

package_create
