#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="mbedtls"
PKG_DESC="Open source, portable, easy to use, readable and flexible TLS library"
PKG_VER="4.3.0"
PKG_LICENSE="Apache-2.0 or GPL-2.0-or-later"
PKG_AUTHOR="The Mbed TLS Contributors"
PKG_URL="https://www.trustedfirmware.org/projects/mbed-tls/"

_build() {
	if [ ! -f $PKG_NAME.tar.bz2 ]; then
		curl -o $PKG_NAME.tar.bz2 -L -O https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-$PKG_VER/mbedtls-$PKG_VER.tar.bz2
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.bz2
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/build/library/libmbedtls.so.$PKG_VER ]; then
		mkdir repo/build
		cd repo/build
		cmake -DCMAKE_INSTALL_PREFIX=$PREFIX -DENABLE_PROGRAMS=Off -DENABLE_TESTING=Off -DUSE_SHARED_MBEDTLS_LIBRARY=On -DCMAKE_C_FLAGS="-D_POSIX_C_SOURCE=200112L -include sys/types.h" -DCMAKE_TOOLCHAIN_FILE=$PAXPATH/homebrew/build_helper.cmake ..
		cmake --build . -j$(nproc)
		cmake --install .
	fi
}

_packaging() {
	cp "$PREFIX/lib/libmbedtls.so.$PKG_VER" $PKG_LIB_DIR/libmbedtls.so.24
	cp "$PREFIX/lib/libmbedx509.so.$PKG_VER" $PKG_LIB_DIR/libmbedx509.so.9
	cp "$PREFIX/lib/libtfpsacrypto.so.1.3.0" $PKG_LIB_DIR/libtfpsacrypto.so.2
}

build_header

build

package_init

packaging

package_create
