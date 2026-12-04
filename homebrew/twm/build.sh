#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="twm"
PKG_DESC="Tab Window Manager for the X Window System"
PKG_VER="1.0.13.1"
PKG_AUTHOR="X.Org Foundation"
PKG_LICENSE="MIT"
PKG_URL="https://xorg.freedesktop.org"
PKG_DEPENDS="libX11 libXt libXmu libXext libSM libICE libXau libXdmcp libxcb"

build_dependency "libX11"
build_dependency "libXt"
build_dependency "libXmu"
build_dependency "libXext"
build_dependency "libSM"
build_dependency "libICE"
build_dependency "libXau"
build_dependency "libXdmcp"
build_dependency "libxcb"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://xorg.freedesktop.org/archive/individual/app/$PKG_NAME-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/src/twm ]; then
		cd repo
		./configure --prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/bin/twm $PKG_BIN_DIR/
}

build_header

build

package_init

packaging

package_create
