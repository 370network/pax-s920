#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="SDL2_gfx"
PKG_DESC="Image decoding for many popular formats for Simple Directmedia Layer"
PKG_VER="1.0.4"
PKG_AUTHOR="Sam Lantinga"
PKG_LICENSE="Simple DirectMedia Layer license"
PKG_URL="https://github.com/ferzkopp/SDL2_gfx/tree/archive/1.0.4"

_build() {
	if [ ! -d repo ]; then
		git clone https://github.com/ferzkopp/SDL2_gfx/ -b archive/1.0.4 --depth 1 repo
	fi

	if [ ! -f repo/.libs/libSDL2_gfx-1.0.so.0.0.2 ]; then
		cd repo
		chmod +x configure autogen.sh
		./autogen.sh
		ac_cv_build="$BUILD" ./configure --with-sdl-prefix=$PREFIX -prefix=$PREFIX --disable-mmx --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libSDL2_gfx-1.0.so.0.0.2 $PKG_LIB_DIR/libSDL2_gfx-1.0.so.0
}

build_header

build

package_init

packaging

package_create
