#!/usr/bin/env bash
# build.sh - Leandro & Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="ncurses"
PKG_DESC="System V Release 4.0 curses emulation library"
PKG_VER="6.6"
PKG_AUTHOR="Thomas E. Dickey"
PKG_LICENSE="X11"
PKG_URL="https://invisible-island.net/ncurses/"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://ftp.gnu.org/gnu/ncurses/$PKG_NAME-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/lib/libncursesw.a ]; then
		cd repo
		./configure --prefix=$PREFIX --host=$HOST --with-shared --without-manpages --without-progs --without-tests --with-terminfo-dirs=/mnt/sdcard/etc/terminfo:/data/app/MAINAPP/etc/terminfo
		make -j$(nproc) install.libs
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libncursesw.so.6.6 $PKG_LIB_DIR/libncursesw.so.6
	mkdir -p "$PKG_BASE_DIR/etc/"
	cp -Pr terminfo $PKG_BASE_DIR/etc/
}


build_header

build

package_init

packaging

package_create
