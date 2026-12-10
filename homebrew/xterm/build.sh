#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="xterm"
PKG_DESC="X11 Terminal App"
PKG_VER="413"
PKG_AUTHOR="Thomas E. Dickey"
PKG_LICENSE="MIT"
PKG_URL="https://invisible-island.net/xterm/"
PKG_DEPENDS="libX11 libXt libXmu libXext libXpm libXaw libSM libICE libXau libXdmcp libxcb ncurses"

build_dependency "libX11"
build_dependency "libXt"
build_dependency "libXmu"
build_dependency "libXext"
build_dependency "libXpm"
build_dependency "libXaw"
build_dependency "libSM"
build_dependency "libICE"
build_dependency "libXau"
build_dependency "libXdmcp"
build_dependency "libxcb"
build_dependency "ncurses"

_build() {
	if [ ! -f $PKG_NAME.tgz ]; then
		curl -o $PKG_NAME.tgz -L -O https://invisible-island.net/archives/xterm/$PKG_NAME-$PKG_VER.tgz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tgz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/xterm ]; then
		cd repo
		CPPFLAGS="$CPPFLAGS -I$PREFIX/include/ncursesw" ./configure --prefix=$PREFIX --host=$HOST --with-x --disable-freetype --without-xft --without-fontconfig
		LIBS="$LIBS -lncursesw" make -j$(nproc) install
		chmod u+w xterm
	fi
}

_packaging() {
	cp -P repo/xterm $PKG_BIN_DIR/
}

build_header

build

package_init

packaging

package_create
