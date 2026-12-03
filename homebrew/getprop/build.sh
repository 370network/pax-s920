#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="getprop"
PKG_DESC="Our custom replacement for the constrained original getprop binary"
PKG_VER="0.1"
PKG_AUTHOR="Morc <morc@370.network>"
PKG_LICENSE="BSD-3-Clause"
PKG_URL="http://370.network/"

_build() {
	if [ ! -f getprop_out.o ]; then
		make
	fi
}

_packaging() {
	cp -P getprop_out.o $PKG_BIN_DIR/getprop
}

build_header

build

package_init

packaging

package_create
