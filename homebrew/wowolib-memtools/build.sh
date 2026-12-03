#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="wowolib memtools"
PKG_DESC="Helpful utilites for operating physical memory addresses"
PKG_VER="1.0"
PKG_AUTHOR="wowo <wowotech>"
PKG_URL="https://www.wowotech.net/soft/186.html"
PKG_LICENSE="GPL-2.0-or-later"

_build() {
	if [ ! -d repo ]; then
		git clone --depth=1 https://github.com/wowotech/wowolib/ repo
	fi

	if [ ! -f repo/devmem/devmvsave ]; then
		cd repo/devmem/
		make -j$(nproc) CC="$CC"
		cd ..
	fi
}

_packaging() {
	cp "repo/devmem/devmcpy" "$PKG_BIN_DIR/"
	cp "repo/devmem/devmd" "$PKG_BIN_DIR/"
	cp "repo/devmem/devmload" "$PKG_BIN_DIR/"
	cp "repo/devmem/devmsave" "$PKG_BIN_DIR/"
	cp "repo/devmem/devmset" "$PKG_BIN_DIR/"
}

build_header

build

package_init

packaging

package_create
