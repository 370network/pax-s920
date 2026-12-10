#!/usr/bin/env bash

# build.sh - codelindro @ 370network

. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="xmp"
PKG_DESC="Extended Module Player command-line module music player"
PKG_VER="4.3.1"
PKG_AUTHOR="cmatsuoka, dmierzej, hipolito, sezero, shd"
PKG_URL="https://xmp.sourceforge.net/"
PKG_LICENSE="Extended Module Player License"
PKG_DEPENDS="libxmp"
build_dependency "libxmp"

_build() {
    if [ ! -d repo ]; then
	git clone https://github.com/libxmp/xmp-cli --depth=1 repo
    fi

    if [ ! -f repo/src/xmp ]; then
        cd repo
	./autogen.sh
        ./configure  --prefix=$PREFIX --host=$HOST
        make -j$(nproc)
    fi
}

_packaging() {
    mkdir -p $PKG_BIN_DIR
    cp -P repo/src/xmp $PKG_BIN_DIR/
}

build_header

build

package_init

packaging

package_create
