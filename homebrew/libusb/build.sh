#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libusb"
PKG_DESC="A cross-platform library to access USB devices"
PKG_VER="1.0.30"
PKG_LICENSE="LGPL-2.1 License"
PKG_URL="https://github.com/libusb/libusb"
PKG_DEPENDS="libudev-zero"

build_dependency "libudev-zero"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/libusb/libusb/archive/refs/tags/v$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/libusb/.libs/libusb-1.0.so.0.6.0 ]; then
		cd repo
		./autogen.sh --host=$HOST --prefix=$PREFIX
		make -j$(nproc) install
	fi
}

_packaging() {
	cp "repo/libusb/.libs/libusb-1.0.so.0.6.0" "$PKG_LIB_DIR/libusb-1.0.so.0"
}

build_header

build

package_init

packaging

package_create
