#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="nano"
PKG_DESC="GNU nano (Nano's ANOther editor, or Not ANOther editor) is an enhanced clone of the Pico text editor"
PKG_VER="9.3"
PKG_AUTHOR="Chris Allegretta"
PKG_LICENSE="GPL-3.0-or-later"
PKG_URL="https://www.nano-editor.org"
PKG_DEPENDS="ncurses"

build_dependency "ncurses"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://ftp.gnu.org/gnu/nano/$PKG_NAME-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/src/nano ]; then
		cd repo
		NCURSESW_CFLAGS="$CFLAGS -I$PREFIX/include/ncursesw" NCURSESW_LIBS="-lncursesw -L$PREFIX/lib" ./configure --prefix=$PREFIX --host=$HOST --enable-tiny --disable-nls
		make -j$(nproc) install
	fi
}

_packaging() {
	cp "repo/src/nano" "$PKG_BIN_DIR"
}

build_header

build

package_init

packaging

package_create
