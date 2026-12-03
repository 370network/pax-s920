#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="FeliCa Reader"
PKG_DESC="WARNING: THIS APP HAS NO UI YET. RUN ONLY THROUGH CLI! Example of using PAX OSAL API to interact with Japanese FeliCa cards"
PKG_VER="1.0.0"
PKG_AUTHOR="HiImMilan <milan.babuljak@hiimmilan.dev>"
PKG_ISAPP=1
PKG_LICENSE="GPL-2.0-or-later"
PKG_URL="http://370.network/"

_build() {
	if [ ! -f felica_reader.o ]; then
		make -j$(nproc)
	fi
}

_packaging() {
	cp icon.png $PKG_APP_DIR
	cp "felica_reader.o" "$PKG_APP_DIR/$_pkg_name.so"
}

build_header

build

package_init

packaging

package_create
