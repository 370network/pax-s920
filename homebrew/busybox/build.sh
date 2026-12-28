#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="busybox"
PKG_DESC="The Swiss Army Knife of Embedded Linux"
PKG_VER="1.38.0"
PKG_LICENSE="GPL-2.0"
PKG_URL="https://busybox.net/"
PKG_TAGS="critical"
PKG_POST_UPGRADE_SCRIPT="./post-script"
PKG_POST_INSTALL_SCRIPT="./post-script"

_build() {
	if [ ! -f $PKG_NAME.tar.bz2 ]; then
		curl -o $PKG_NAME.tar.bz2 -L -O https://busybox.net/downloads/busybox-$PKG_VER.tar.bz2
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.bz2
		mv $PKG_NAME-$PKG_VER repo
	fi

	build_apply_all_patches "repo"

	if [ ! -f repo/busybox ]; then
		cd repo
		make ARCH=arm CROSS_COMPILE=$HOST- CONFIG_PREFIX="$PREFIX" defconfig
		#make it happy for our ancient glibc
		sed -i.h 's|^CONFIG_USE_BB_CRYPT_YES=y$|# CONFIG_USE_BB_CRYPT_YES is not set|' .config
		sed -i.h 's|^CONFIG_SEEDRNG=y|# CONFIG_SEEDRNG is not set|' .config
		sed -i.h 's|^CONFIG_FEATURE_IP_LINK_CAN=y|# CONFIG_FEATURE_IP_LINK_CAN is not set|' .config
		sed -i.h 's|^CONFIG_FEATURE_NSLOOKUP_BIG=y|# CONFIG_FEATURE_NSLOOKUP_BIG is not set|' .config
		make ARCH=arm CROSS_COMPILE=$HOST- CONFIG_PREFIX="$PREFIX" -j$(nproc) install
	fi
}

_packaging() {
	cp "repo/busybox" $PKG_BIN_DIR
}

build_header

build

package_init

packaging

package_create
