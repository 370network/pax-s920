#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="dropbear"
PKG_DESC="Small SSH server and client"
PKG_VER="95"
PKG_LICENSE="MIT"
PKG_AUTHOR="Matt Johnston"
PKG_URL="https://matt.ucc.asn.au/dropbear/dropbear.html"
#PKG_TAGS="critical"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/mkj/dropbear/archive/refs/tags/DROPBEAR_2026.$PKG_VER.tar.gz
	fi

	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv $PKG_NAME-DROPBEAR_2026.$PKG_VER repo
	fi

	if [ ! -f repo/dropbearmulti ]; then
		cd repo
		./configure --host=$HOST
		make PROGRAMS="dropbear dropbearconvert dbclient dropbearkey scp" PREFIX=$PREFIX DESTDIR=$PREFIX MULTI=1 -j$(nproc) install
	fi
}

_packaging() {
	mkdir $PKG_BASE_DIR/dropbear/
	cp "$PREFIX/usr/local/bin/dropbearmulti" $PKG_BASE_DIR/dropbear/dropbearmulti
	cp "dropbear.sh" $PKG_BASE_DIR/dropbear/dropbear.sh
	mkdir $PKG_ETC_DIR/loki
	ln -s /data/app/MAINAPP/dropbear/dropbear.sh $PKG_ETC_DIR/loki/dropbear.sh
}

build_header

build

package_init

packaging

package_create
