#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="GPMD85Emulator"
PKG_DESC="The emulator of your 8-bit Tesla!"
PKG_VER="0.14.2608"
PKG_AUTHOR="rombor [Roman Borik], mborik [Martin Borik], ub880d, mikezt, a8jan, SinDiKaT"
PKG_LICENSE="GPL-3.0-or-later"
PKG_URL="https://github.com/mborik/GPMD85Emulator"
PKG_DEPENDS="SDL2"
PKG_ISAPP=1

build_dependency "SDL2"

_build() {
        if [ ! -f $PKG_NAME.tar.gz ]; then
                curl -o $PKG_NAME.tar.gz -L -O https://github.com/mborik/GPMD85Emulator/releases/download/v$PKG_VER/GPMD85Emulator.v$PKG_VER.tar.gz
        fi

        if [ ! -d repo ]; then
                tar -xf $PKG_NAME.tar.gz
                mv $PKG_NAME repo
        fi

	build_apply_all_patches "repo"

	if [ ! -f repo/GPMD85emu ]; then
		cd repo
		autoreconf -vfi
		./configure --host=$HOST --prefix=$PREFIX
		make CXXFLAGS="$CXXFLAGS -DSOFTRENDER -fno-sized-deallocation -include cpp_compat.h" LDFLAGS="$LDFLAGS" CFLAGS="$CFLAGS" -j$(nproc)
	fi
}


build_header

build

package_init

_packaging() {
	cp icon.png $PKG_APP_DIR
	cp "repo/GPMD85emu" "$PKG_APP_DIR/GPMD85Emulator_bin"
	cp "GPMD85Emulator_Loader" "$PKG_APP_DIR/$_pkg_name"
	cp -r "repo/rom" "$PKG_APP_DIR/"
	mkdir "$PKG_APP_DIR/.gpmd85emu/"
	mkdir "$PKG_APP_DIR/res/"
	cp "default.conf" "$PKG_APP_DIR/.gpmd85emu/"
	cp "repo/res/base.fnt" "$PKG_APP_DIR/res/"
	cp "repo/res/statusbar.bmp" "$PKG_APP_DIR/res/"
}

packaging

package_create
