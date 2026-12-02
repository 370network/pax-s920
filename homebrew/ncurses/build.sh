#!/bin/sh
# build.sh - Morc @ 370network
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
		make -j$(nproc) install
	fi
}


_stage_terminfo() {
    letter="${1%"${1#?}"}"
    hex=$(printf '%02x' "'$letter")

    # check if "letter"-based path exists, fall back to hex path otherwise
    src="$PREFIX/share/terminfo/$letter/$1"
    [ -f "$src" ] || src="$PREFIX/share/terminfo/$hex/$1"

    # pax will always get "letter" path
    mkdir -p "$PKG_BASE_DIR/etc/terminfo/$letter/"
    cp -P "$src" "$PKG_BASE_DIR/etc/terminfo/$letter/"
}

_packaging() {
    cp -P "$PREFIX/lib/libncursesw.so" "$PKG_LIB_DIR"
    cp -P "$PREFIX/lib/libncursesw.so.6" "$PKG_LIB_DIR"
    cp -P "$PREFIX/lib/libncursesw.so.6.6" "$PKG_LIB_DIR"

    _stage_terminfo linux
    _stage_terminfo vt220
    _stage_terminfo xterm-256color
}


build_header

build

package_init

packaging

package_create
