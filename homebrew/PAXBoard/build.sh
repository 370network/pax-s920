#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="PAXBoard"
PKG_DESC="The Homebrew Launcher"
PKG_VER="1.3"
PKG_AUTHOR="370network"
PKG_LICENSE="GPL-2.0-or-later"
PKG_URL="http://370.network/"
PKG_TAGS="critical"

_build() {
	if [ ! -f Launcher.so ]; then
		make
	fi
}

_packaging() {
	mkdir -p $PKG_BASE_DIR/paxboard/lib
	cp Launcher.so $PKG_BASE_DIR/paxboard/lib/libosal.so
	cp mainapp $PKG_BASE_DIR
	chown 999:999 $PKG_BASE_DIR/mainapp
	chmod 0777 $PKG_BASE_DIR/mainapp
}

build_header

build

package_init

packaging

package_create
