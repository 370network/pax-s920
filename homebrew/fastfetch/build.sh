#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="fastfetch"
PKG_DESC="Like neofetch, but much faster because written in C"
PKG_VER="2.72.0"
PKG_AUTHOR="Linus Dierheimer, Carter Li and contributors"
PKG_LICENSE="MIT"
PKG_URL="https://github.com/fastfetch-cli/fastfetch"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/fastfetch-cli/fastfetch/archive/refs/tags/$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	cp patches/l.inc repo/src/logo/ascii/l.inc
	cp patches/linux.txt repo/src/logo/ascii/l/linux.txt

	if [ ! -f repo/build/fastfetch ]; then
		cd repo
		mkdir -p build
		cd build
		cmake .. -DCMAKE_INSTALL_PREFIX=$PREFIX -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTS=OFF -DMODULE_DISABLE_GPU=ON -DBUILD_FLASHFETCH=OFF -DCMAKE_C_FLAGS="-D_GNU_SOURCE -DO_PATH=O_RDONLY -I$(pwd)/../../patches -include $(pwd)/../../patches/ff_drm_stubs.h -include $(pwd)/../../patches/uchar.h" -DCMAKE_TOOLCHAIN_FILE=$PAXPATH/homebrew/build_helper.cmake
		make -j$(nproc) install
	fi
}

_packaging() {
	cp "repo/build/fastfetch" "$PKG_BIN_DIR"
}

build_header

build

package_init

packaging

package_create
