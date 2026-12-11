#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="SDL2_image"
PKG_DESC="Image decoding for many popular formats for Simple Directmedia Layer"
PKG_VER="2.9.0"
PKG_AUTHOR="Sam Lantinga"
PKG_LICENSE="Simple DirectMedia Layer license"
PKG_URL="https://github.com/libsdl-org/SDL_image"

_build() {
	if [ ! -d repo ]; then
		git clone https://github.com/libsdl-org/SDL_image/ -b SDL2 --depth 1 repo
	fi

	if [ ! -f repo/.libs/libSDL2_image-2.0.so.0.900.0 ]; then
		cd repo
		./autogen.sh
		./configure --disable-avif --disable-jpg-shared --disable-jxl --disable-png-shared --disable-svg --disable-tif --disable-xcf --disable-xpm --disable-xv --disable-webp --disable-qoi --disable-lbm --disable-pcx --disable-sdltest --with-sdl-prefix=$PREFIX -prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp -P $PREFIX/lib/libSDL2_image-2.0.so.0.900.0 $PKG_LIB_DIR/libSDL2_image-2.0.so.0
}

build_header

build

package_init

packaging

package_create
