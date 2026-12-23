#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="apkomat"
PKG_DESC="Prolin package manager built around the apk library"
PKG_VER="0.2"
PKG_AUTHOR="Morc <morc@370.network>"
PKG_DEPENDS="libapk"
PKG_ISAPP=1
PKG_TAGS="critical" #lets leave it non uninstallable, shrug

_build() {
	if [ ! -d repo ]; then
		git clone https://github.com/TheMorc/apkomat --depth 1 repo
	fi

	if [ ! -f repo/apkomat.o ]; then
		APKOVER=$PKG_VER make -j$(nproc) -C repo
	fi
}

build_header

build

package_init

_packaging() {
	cp repo/icon.png $PKG_APP_DIR
	cp "repo/apkomat.o" "$PKG_APP_DIR/$_pkg_name"
}

packaging

package_create
