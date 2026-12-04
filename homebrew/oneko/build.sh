#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="oneko"
PKG_DESC="Cat chases the cursor around the screen"
PKG_VER="1.2"
PKG_AUTHOR="Tatsuya Kato, Masayuki Koba"
PKG_LICENSE="Public Domain"
PKG_URL="http://www.daidouji.com/oneko/"
PKG_DEPENDS="TinyX libX11 libXext"

build_dependency "libX11"
build_dependency "libXext"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L http://www.daidouji.com/oneko/distfiles/oneko-1.2.sakura.5.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv oneko-1.2.sakura.5 repo
	fi

        if [ ! -f repo/oneko ]; then
                cd repo
                $CC $CFLAGS oneko.c $LDFLAGS -Wl,-rpath-link,$PREFIX/lib -lX11 -lXext -lm -o oneko
	fi
}

_packaging() {
	cp -P repo/oneko $PKG_BIN_DIR/
}

build_header

build

package_init

packaging

package_create
