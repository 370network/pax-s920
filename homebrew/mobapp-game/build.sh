#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="mobapp-game"
PKG_DESC="A crossplatform game based on emini physics engine"
PKG_VER="0.9.8"
PKG_AUTHOR="vipaoL, packaged by Morc @ 370network"
PKG_LICENSE="GPL-3.0"
PKG_URL="https://github.com/vipaoL/mobapp-game"
PKG_DEPENDS="java8-jre TinyX libXrender"
PKG_ISAPP=1

build_dependency "TinyX"
build_dependency "libXrender"

_build() {
	mkdir repo

	if [ ! -f repo/mobapp-game-v$PKG_VER.jar ]; then
		curl -o repo/mobapp-game-v$PKG_VER.jar -L -O https://github.com/vipaoL/mobapp-game/releases/download/v$PKG_VER/mobapp-game-desktop-v$PKG_VER.jar
	fi
}

_packaging() {
	cp gameicon.png $PKG_APP_DIR/icon.png
	cp "repo/mobapp-game-v$PKG_VER.jar" "$PKG_APP_DIR/$_pkg_name.jar"
	cp "mobapp_loader" $PKG_APP_DIR/$_pkg_name
}

build_header

build

package_init

packaging

package_create
