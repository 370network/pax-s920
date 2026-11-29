#!/bin/sh
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="Rockbox"
PKG_DESC="Rockbox is a free replacement firmware for digital music players"
PKG_VER="4.0"
PKG_AUTHOR="ID Software, maximevince, Morc @ 370network"
PKG_ISAPP=1

_build() {
	#if [ ! -f $PKG_NAME.tar.gz ]; then
#		curl -o $PKG_NAME.tar.gz -L -O https://github.com/Rockbox/rockbox/archive/refs/tags/v$PKG_VER-final.tar.gz
#	fi
#	
#	if [ ! -d repo ]; then
#		tar -xf $PKG_NAME.tar.gz
#		mv rockbox-$PKG_VER-final repo
#	fi
#	
#	if [ ! -f repo/build/rockboxui ]; then
#		cd repo
#		mkdir build
#		cd build
#		PATH="$PREFIX/bin:$PATH" ARG_COMPILER_PREFIX="$HOST-" ../tools/configure --target=200 --type=N --prefix=$PREFIX
#		#sed -i 's| -g | -g0 -fPIC -shared -nostartfiles |' Makefile
#		#sed -i 's|^export SHARED_CFLAGS=|export SHARED_CFLAGS=-g0 |' Makefile
#		#sed -i 's|^export LDOPTS=|export LDOPTS=-shared |' Makefile
#		sed -i 's|^export MEMORYSIZE=64|export MEMORYSIZE=32|' Makefile
#		sed -i '1c\#!/usr/bin/env perl' ../tools/addtargetdir.pl ../tools/buildzip.pl ../tools/genlang ../tools/updatelang
#		make EXTRA_DEFINES="-include ../../patches/undef.h $EXTRA_DEFINES" -j$(nproc)
#		make install
#	fi
	
	if [ ! -f repo.zip ]; then
		wget https://github.com/Rockbox/rockbox/archive/d13029ebdd0ed9430977097431d292081d78f431.zip -O repo.zip
	fi

	if [ ! -d repo ]; then
		unzip repo.zip
		mv rockbox-d13029ebdd0ed9430977097431d292081d78f431 repo
	fi

	build_apply_all_patches "repo"

	if [ ! -f repo/build/rockboxui ]; then
		cd repo
		mkdir build
		cd build
		export PATH="$PREFIX/bin:$PATH"
		export CROSS_COMPILE=$TOOLCHAIN/bin/$HOST-
		../tools/configure --target=64 --type=S --prefix=$PREFIX
		sed -i 's| -g | -g0 -fPIC -mcpu=arm1136j-s -fno-strict-aliasing -funroll-all-loops -ffunction-sections -fdata-sections -fcommon |' Makefile
		sed -i 's|^export SHARED_CFLAGS=|export SHARED_CFLAGS=-g0 -fcommon |' Makefile
		sed -i 's|^export LDOPTS=|export LDOPTS=-s -Wl,--gc-sections -Wl,-rpath,$$ORIGIN:$$ORIGIN/lib:/data/app/MAINAPP/lib:/mnt/sdcard/lib:/lib |' Makefile
		sed -i 's|^export MEMORYSIZE=64|export MEMORYSIZE=32|' Makefile
		sed -i '1c\#!/usr/bin/env perl' ../tools/addtargetdir.pl ../tools/buildzip.pl ../tools/mkinfo.pl 
		sed -i '1c\#!/usr/bin/env -S perl -s' ../tools/genlang 
		sed -i '1c\#!/usr/bin/env -S perl -s -w' ../tools/updatelang
		make -j$(nproc)
		make install
	fi
}

_packaging() {
	cp "icon.png" "$PKG_APP_DIR/"
	cp -RP "repo/build/rockboxui" "$PKG_APP_DIR/$_pkg_name"
	mkdir "$PKG_APP_DIR/rockbox"
	cp -RP "$PREFIX/.rockbox" "$PKG_APP_DIR/rockbox/.rockbox"
}

build_header

build

package_init

packaging

package_create
