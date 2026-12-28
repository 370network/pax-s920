#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="curl"
PKG_DESC="Utility that provides fast incremental file transfer"
PKG_VER="8.24.0"
PKG_LICENSE="curl"
PKG_AUTHOR="The cURL Project, Daniel Stenberg, <daniel@haxx.se>, et al."
PKG_URL="https://curl.se"
PKG_DEPENDS="mbedtls ca-certificates"

build_dependency "mbedtls"
build_dependency "zlib"
build_dependency "ca-certificates"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://curl.se/download/curl-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/src/.libs/curl ]; then
		cd repo
		./configure --host=$HOST --prefix=$PREFIX  --with-mbedtls --with-ca-bundle=/etc/ca-certificates.crt --without-ca-path --without-libpsl
		make -j$(nproc) install
	fi
}

_packaging() {
	cp "$PREFIX/bin/curl" $PKG_BIN_DIR
	cp "$PREFIX/lib/libcurl.so.4.8.0" $PKG_LIB_DIR/libcurl.so.4
}

build_header

build

package_init

packaging

package_create
