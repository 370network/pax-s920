#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="rsync"
PKG_DESC="Utility that provides fast incremental file transfer"
PKG_VER="3.5.3"
PKG_LICENSE="GPL-3.0"
PKG_AUTHOR="The Rsync Project"
PKG_URL="https://rsync.samba.org"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/RsyncProject/rsync/releases/download/v$PKG_VER/rsync-$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/rsync ]; then
		cd repo
		./configure --host=$HOST --disable-xxhash --disable-zstd --disable-lz4 --disable-idn --prefix=$PREFIX
		make -j$(nproc) install
	fi
}

_packaging() {
	cp "$PREFIX/bin/rsync" $PKG_BIN_DIR
}

build_header

build

package_init

packaging

package_create
