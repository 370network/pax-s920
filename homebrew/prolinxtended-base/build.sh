#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="prolinxtended-base"
PKG_DESC="Base files package for ProlinXtended"
PKG_VER="1.0"
#PKG_TAGS="critical"
PKG_POST_UPGRADE_SCRIPT="./post-script"
PKG_POST_INSTALL_SCRIPT="./post-script"

_packaging() {
	cp "os-release" $PKG_ETC_DIR
}

build_header

package_init

packaging

package_create
