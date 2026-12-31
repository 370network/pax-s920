#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="tmux"
PKG_DESC="terminal multiplexer: it enables a number of terminals to be created, accessed, and controlled from a single screen"
PKG_VER="3.8"
PKG_AUTHOR="Nicholas Marriott"
PKG_LICENSE="ISC"
PKG_URL="https://tmux.app/"
PKG_DEPENDS="ncurses libevent"

build_depends "ncurses"
build_depends "libevent"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/tmux/tmux/releases/download/$PKG_VER/tmux-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	build_apply_all_patches "repo"

	if [ ! -f repo/tmux ]; then
		cd repo
		LIBNCURSESW_CFLAGS="$CFLAGS -I$PREFIX/include/ncursesw" LIBNCURSESW_LIBS="-lncursesw -L$PREFIX/lib" ./configure --prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp "repo/tmux" "$PKG_BIN_DIR"
}

build_header

build

package_init

packaging

package_create
