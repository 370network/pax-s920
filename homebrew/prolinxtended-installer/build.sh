#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="ProlinXtended Installer"
PKG_DESC="Installer for the ProlinXtended suite"
PKG_VER="1.0"
PKG_AUTHOR="Morc <morc@370.network>"
PKG_ISAPP=1

build_dependency "apkomat"
build_dependency "apk-tools"
build_dependency "libxui_shim"
build_dependency "PAXBoard"

_packaging() {
	cp "prolinxtended-loader" $PKG_APP_DIR/$_pkg_name
	cp "px-installer" $PKG_APP_DIR
	cp "icon.png" $PKG_APP_DIR

	mkdir -p prolinxtended-stash/paxboard/lib/
	cp -r $PAXPATH/homebrew/PAXBoard/Launcher.so prolinxtended-stash/paxboard/lib/libosal.so
	cp -r $PAXPATH/homebrew/libxui_shim/pkg_output/lib/libxui.so prolinxtended-stash/lib
	cp -r $PAXPATH/homebrew/apk-tools/pkg_output/lib/libapk.so.3.0.0 prolinxtended-stash/lib
	cp -r $PAXPATH/homebrew/apkomat/pkg_output/* prolinxtended-stash/
	cp -r prolinxtended-stash/ $PKG_BASE_DIR/
}

build_header

package_init

packaging

package_create

rm *.apk
