#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="ncurses"
PKG_DESC="System V Release 4.0 curses emulation library"
PKG_VER="6.6"
PKG_AUTHOR="Thomas E. Dickey"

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
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P "$PREFIX/lib/libncursesw.so" "$PKG_LIB_DIR"
	cp -P "$PREFIX/lib/libncursesw.so.6" "$PKG_LIB_DIR"
	cp -P "$PREFIX/lib/libncursesw.so.6.6" "$PKG_LIB_DIR"
	mkdir -p "$PKG_BASE_DIR/etc/terminfo/v"
	mkdir -p "$PKG_BASE_DIR/etc/terminfo/x"
	mkdir -p "$PKG_BASE_DIR/etc/terminfo/l"
	cp -P "$PREFIX/share/terminfo/l/linux" "$PKG_BASE_DIR/etc/terminfo/l/"
	cp -P "$PREFIX/share/terminfo/v/vt220" "$PKG_BASE_DIR/etc/terminfo/v/"
	cp -P "$PREFIX/share/terminfo/x/xterm-256color" "$PKG_BASE_DIR/etc/terminfo/x/"
}

build_header

build

package_init

packaging

package_create
