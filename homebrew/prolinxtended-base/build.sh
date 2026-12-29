#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="prolinxtended-base"
PKG_DESC="Base files package for ProlinXtended"
PKG_VER="1.0"
PKG_TAGS="critical"
PKG_POST_UPGRADE_SCRIPT="./post-script"
PKG_POST_INSTALL_SCRIPT="./post-script"

_packaging() {
	mkdir $PKG_BASE_DIR/tmp
	cp "os-release" $PKG_BASE_DIR/tmp/os-release_tmp
	cp "startup.rc" $PKG_BASE_DIR
	chown 999:999 $PKG_BASE_DIR/startup.rc
	chmod 777 $PKG_BASE_DIR/startup.rc
}

build_header

package_init

packaging

package_create
