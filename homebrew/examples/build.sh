#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="LibOSAL Test"
PKG_DESC="A very simple example app that tests the Prolin OSAL library"
PKG_VER="1.0.0"
PKG_AUTHOR="HiImMilan & Morc @ 370network"
PKG_ISAPP=1
PKG_LICENSE="GPL-2.0-or-later"
PKG_URL="http://370.network/"

_build() {
	if [ ! -f osal_test.so ]; then
		make -j$(nproc)
	fi
}

_packaging() {
	cp osal_icon.png $PKG_APP_DIR/icon.png
	cp "osal_test.so" "$PKG_APP_DIR/$_pkg_name.so"
}

build_header

build

package_init

packaging

package_create



PKG_NAME="LibXUI Test"
PKG_DESC="A very simple example app that tests the Prolin XUI library"

_build() {
	if [ ! -f xui_test.so ]; then
		make -j$(nproc)
	fi
}

_packaging() {
	cp xui_icon.png $PKG_APP_DIR/icon.png
	cp "xui_test.so" "$PKG_APP_DIR/$_pkg_name.so"
}

build_header

build

package_init

packaging

package_create



PKG_NAME="LibXUI Multitap Test"
PKG_DESC="XUI test app for the XuiImeAttr and XuiGetHzString"

_build() {
	if [ ! -f xui_multitap.so ]; then
		make -j$(nproc)
	fi
}

_packaging() {
	cp xui_icon.png $PKG_APP_DIR/icon.png
	cp "xui_multitap.so" "$PKG_APP_DIR/$_pkg_name.so"
}

build_header

build

package_init

packaging

package_create

#deliberately not keeping apks from this, these are just examples
#not meant to be distributed in the repo
rm *.apk
