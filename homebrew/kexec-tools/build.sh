#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="kexec-tools"
PKG_DESC="Userspace portion of Kexec"
PKG_VER="2.0.26"
PKG_AUTHOR="Simon Horman"
PKG_LICENSE="GPL-2.0"
PKG_URL="https://github.com/horms/kexec-tools"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/horms/kexec-tools/archive/refs/tags/v$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	build_apply_all_patches "repo"

	if [ ! -f repo/build/sbin/kexec ]; then
		cd repo
		./bootstrap
		./configure --prefix=$PREFIX --host=$HOST
		make -j$(nproc) install
	fi
}

_packaging() {
	cp "repo/build/sbin/kexec" $PKG_BIN_DIR
}

build_header

build

package_init

packaging

package_create
