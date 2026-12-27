#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libudev-zero"
PKG_DESC="libudev provides a set of functions for accessing the udev database and querying sysfs"
PKG_VER="1.0.5"
PKG_AUTHOR="illiliti, mcatalancid"
PKG_LICENSE="ISC License"
PKG_URL="https://github.com/illiliti/libudev-zero"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/illiliti/libudev-zero/archive/refs/tags/$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/build/libudev.so.1 ]; then
		cd repo
		meson setup build --cross-file $PAXPATH/homebrew/build_helper.meson --prefix=$PREFIX --buildtype=plain
		meson install -C build
	fi
}

_packaging() {
	cp "repo/build/libudev.so.1" $PKG_LIB_DIR
}

build_header

build

package_init

packaging

package_create
