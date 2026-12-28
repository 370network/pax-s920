#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="boot2debug"
PKG_DESC="Reboot your PAX into the official Debug2 mode. This also lets you have the serial console (115200 baud) on the bottom side pins used for the base"
PKG_VER="1.0"
PKG_AUTHOR="Morc @ 370network"
PKG_DEPENDS="kexec-tools kexec-module"
PKG_ISAPP=1

build_dependency "kexec-tools"

_packaging() {
	cp icon.png $PKG_APP_DIR
	cp boot2debug "$PKG_APP_DIR/$_pkg_name"
}

build_header

package_init

packaging

package_create
