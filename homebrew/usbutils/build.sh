#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="usbutils"
PKG_DESC="USB utilities for Linux, including lsusb"
PKG_VER="020"
PKG_AUTHOR="Greg Kroah-Hartman"
PKG_LICENSE="GPL-2.0-or-later"
PKG_URL="https://github.com/gregkh/usbutils"
PKG_DEPENDS="libudev-zero libusb"

build_dependency "libudev-zero"
build_dependency "libusb"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/gregkh/usbutils/archive/refs/tags/v$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/build/lsusb ]; then
		cd repo
		meson setup build --cross-file $PAXPATH/homebrew/build_helper.meson --prefix=$PREFIX --buildtype=plain
		meson compile -C build
	fi
}

_packaging() {
	cp "repo/build/lsusb" $PKG_BIN_DIR
	cp "repo/usb-devices" $PKG_BIN_DIR
}

build_header

build

package_init

packaging

package_create
