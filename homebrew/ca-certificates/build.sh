#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="ca-certificates"
PKG_DESC="Mozilla's CA bundle"
PKG_VER="1.0"

_build() {
	if [ ! -f ca-certificates.crt.o ]; then
		curl -o ca-certificates.crt.o -L -O https://curl.se/ca/cacert.pem
	fi
}

_packaging() {
	mkdir $PKG_BASE_DIR/etc
	cp "ca-certificates.crt.o" $PKG_BASE_DIR/etc/ca-certificates.crt
}

build_header

build

package_init

packaging

package_create
