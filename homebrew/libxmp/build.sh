#!/usr/bin/env bash

# build.sh - Morc @ 370network

. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libxmp"
PKG_DESC="Extended Module Player library"
PKG_VER="4.7.4"
PKG_AUTHOR="cmatsuoka, dmierzej, hipolito, sezero, shd"
PKG_URL="https://xmp.sourceforge.net/"
PKG_LICENSE="Extended Module Player License"

_build() {
    if [ ! -d repo ]; then
	git clone https://github.com/libxmp/libxmp --depth=1 repo
    fi

    if [ ! -f repo/lib/libxmp.so.$PKG_VER ]; then
        cd repo
	./autogen.sh
        ./configure --prefix=$PREFIX --host=$HOST --enable-shared --disable-static
        make -j$(nproc) install
    fi
}

_packaging() {
    cp -P $PREFIX/lib/libxmp.so $PKG_LIB_DIR/
    cp -P $PREFIX/lib/libxmp.so.4 $PKG_LIB_DIR/
    cp -P $PREFIX/lib/libxmp.so.$PKG_VER $PKG_LIB_DIR/
}

build_header

build

package_init

packaging

package_create
