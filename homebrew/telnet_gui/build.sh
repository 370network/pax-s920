#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="telnet_gui"
PKG_DESC="Rewritten version of Pax Telnet. Replaced with SSH"
PKG_VER="1.0"
PKG_AUTHOR="Martin Hinner, Andy, sindikat"
PKG_ISAPP=1
PKG_URL="https://github.com/370network/pax-s920/tree/main/homebrew/telnet_gui"

_build() {
	if [ ! -f telnet.so ]; then
		make -j$(nproc)
	fi
}

_packaging() {
	cp icon.png $PKG_APP_DIR
	cp "telnet.so" "$PKG_APP_DIR/$_pkg_name.so"
}

build_header

build

package_init

packaging

package_create
