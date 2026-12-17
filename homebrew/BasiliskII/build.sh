#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="Basilisk II"
PKG_DESC="Macintosh 68k Emulator"
PKG_VER="1.0"
PKG_AUTHOR="Christian Bauer et al, Adam and Morc @ 370network"
PKG_LICENSE="GPL-2.0-or-later"
PKG_URL="https://basilisk.cebix.net"
PKG_ISAPP=1
PKG_DEPENDS="SDL gmp mpfr"

build_dependency "gmp"
build_dependency "mpfr"
build_dependency "SDL"

_build() {
	if [ ! -d repo-macemu ]; then
		git clone https://github.com/kanjitalk755/macemu --depth 1 repo-macemu
	fi
	
	build_apply_all_patches "repo-macemu"
	
	if [ ! -d repo ]; then
		cp -r repo-macemu/BasiliskII repo
	fi
	
	if [ ! -f repo/src/Unix/Makefile ]; then
		cd repo/src/Unix
		unset CC
		unset CXX
		unset LD
		unset GXX
		unset AS
		unset LD_LIBRARY_PATH
		unset CPPFLAGS
		unset LIBS
		unset BUILD_CFLAGS
		unset BUILD_CPPFLAGS
		NO_CONFIGURE=1 ./autogen.sh
		./configure --host=$HOST_GLIBC --prefix=$PREFIX --with-sdl1 BII_CROSS_HAVE_EXTENDED_SIGNALS=yes CPPFLAGS="$CXXFLAGS -I$PREFIX/include" LDFLAGS="$LDFLAGS -L$PREFIX/lib -static-libstdc++ -static-libgcc" sdl_LIBS="-lSDL" LIBS="-lSDL" sdl_CFLAGS="-I$PREFIX/include/SDL"
	fi
	
	if [ ! -f repo/src/Unix/BasiliskII ]; then
		make -j$(nproc)
		$STRIP BasiliskII
	fi
}

_packaging() {
	cp "repo/src/Unix/BasiliskII" "$PKG_APP_DIR/BasiliskII_bin"
	cp "icon.png" "$PKG_APP_DIR/"
	cp "keycodes_iso" "$PKG_APP_DIR/"
	cp "BasiliskII_Loader" "$PKG_APP_DIR/$_pkg_name"
}

build_header

build

package_init

packaging

package_create
