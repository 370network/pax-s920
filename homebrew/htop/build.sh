#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="htop"
PKG_DESC="Interactive process viewer"
PKG_VER="3.5.3"
PKG_AUTHOR="Hisham Muhammad & htop developer team"
PKG_LICENSE="GPL-2.0-or-later"
PKG_URL="https://htop.dev"
PKG_DEPENDS="ncurses"

build_dependency "ncurses"

_build() {
	if [ ! -f $PKG_NAME.tar.xz ]; then
		curl -o $PKG_NAME.tar.xz -L -O https://github.com/htop-dev/htop/releases/download/$PKG_VER/htop-$PKG_VER.tar.xz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.xz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/htop ]; then
		cd repo
		CPPFLAGS="-I$PREFIX/include/ncursesw $CPPFLAGS" ./configure --prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp "repo/htop" "$PKG_BIN_DIR"
}

build_header

build

package_init

packaging

package_create
