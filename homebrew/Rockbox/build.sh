#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="Rockbox"
PKG_DESC="Rockbox is a free replacement firmware for digital music players"
PKG_VER="4.0"
PKG_AUTHOR="The Rockbox Crew, Morc @ 370network"
PKG_LICENSE="GPL-2.0-or-later"
PKG_URL="https://www.rockbox.org"
PKG_ISAPP=1
PKG_DEPENDS="SDL2"

_build() {
	if [ ! -f $PKG_NAME.tar.gz ]; then
		curl -o $PKG_NAME.tar.gz -L -O https://github.com/Rockbox/rockbox/archive/refs/tags/v$PKG_VER-final.tar.gz
	fi
	
	if [ ! -d repo ]; then
		tar -xf $PKG_NAME.tar.gz
		mv rockbox-$PKG_VER-final repo
	fi

	build_apply_all_patches "repo"

	if [ ! -f repo/build/autoconf.h ]; then
		cd repo
		mkdir build
		cd build
		PATH="$PREFIX/bin:$PATH" ../tools/configure --target=sdlapp --type=N --compiler-prefix=${HOST_GLIBC}- --lcdwidth=240 --lcdheight=320 --prefix=$PREFIX --sdl-threads
		sed -i.h 's| -g | -O2 -D__OPTIMIZE_SIZE__ -g0 -mcpu=arm1136j-s -fno-strict-aliasing -ffunction-sections -fdata-sections -fcommon |' Makefile
		sed -i.h 's|^export LDOPTS=|export LDOPTS= -Wl,--gc-sections -Wl,-rpath,$$ORIGIN:$$ORIGIN/lib:/data/app/MAINAPP/lib:/mnt/sdcard/lib:/lib:/base/usr/lib |' Makefile
		sed -i.h 's|^export MEMORYSIZE=64|export MEMORYSIZE=32|' Makefile
		#macOS stuff
		sed -i.h 's|^export SHARED_LDFLAGS=.*|export SHARED_LDFLAGS=-shared|' Makefile
		sed -i.h 's/LDMAP_OPT=-map/LDMAP_OPT=-Map/' Makefile
		#mostly only nixos fixes
		sed -i.h '1c\#!/usr/bin/env perl' ../tools/addtargetdir.pl ../tools/buildzip.pl ../tools/mkinfo.pl 
		sed -i.h '1c\#!/usr/bin/env -S perl -s' ../tools/genlang 
		sed -i.h '1c\#!/usr/bin/env -S perl -s -w' ../tools/updatelang
		#todo: better path folders and shit
		sed -i.h "s|^#define ROCKBOX_DIR .*|#define ROCKBOX_DIR \"./data/rockbox\"|" autoconf.h
		sed -i.h "s|^#define ROCKBOX_SHARE_PATH .*|#define ROCKBOX_SHARE_PATH \"./data\"|" autoconf.h
		sed -i.h "s|^#define ROCKBOX_BINARY_PATH .*|#define ROCKBOX_BINARY_PATH \"./data\"|" autoconf.h
		sed -i.h "s|^#define ROCKBOX_LIBRARY_PATH .*|#define ROCKBOX_LIBRARY_PATH \"./data\"|" autoconf.h
		cd ../..
	fi

	if [ ! -f repo/build/rockbox ]; then
		cd repo/build/
		make -j$(nproc) VERSION=$PKG_VER
		if [ -d "$PREFIX/share/rockbox" ]; then
			rm -rf "$PREFIX/share/rockbox"
		fi
		make -j$(nproc) install
	fi
}

_packaging() {
	cp "icon.png" "$PKG_APP_DIR/"
	cp -RP "Rockbox_Loader" "$PKG_APP_DIR/$_pkg_name"
	cp -RP "repo/build/rockbox" "$PKG_APP_DIR/Rockbox_bin"
	mkdir "$PKG_APP_DIR/data/"
	cp -RP "$PREFIX/share/rockbox/" "$PKG_APP_DIR/data/rockbox"
	cp -RP "$PREFIX/lib/rockbox/codecs" "$PKG_APP_DIR/data/rockbox/"
	cp -RP "$PREFIX/lib/rockbox/rocks" "$PKG_APP_DIR/data/rockbox/"
}

build_header

build

package_init

packaging

package_create
