#!/usr/bin/env bash
# pax-build envset
# 2nd revision | 2026

#script path for shells that give us the path
if [ -n "${BASH_VERSION-}" ]; then
	PAXPATH=${BASH_SOURCE}
elif [ -n "${ZSH_VERSION-}" ]; then
	eval 'PAXPATH=${(%):-%x}'
fi

#evaluate to a folder
if [ -n "${PAXPATH:-}" ] && [ -f "$PAXPATH" ]; then
	PAXPATH=$(CDPATH= cd -P "$(dirname "$PAXPATH")" 2>/dev/null && pwd -P) || return 1
fi

#check if saner shells assigned the folder
if [ -z "${PAXPATH:-}" ]; then
	if [ ! -f ./env.sh ]; then #ash on postmarketOS doesn't get it
		echo "[!] Please traverse into the folder with toolchain." >&2
		return 1
	fi

	#use current pwd because env.sh exists in the current folder 
	PAXPATH=$(pwd -P) || return 1
fi
export PAXPATH

#get platform
eval "$(/usr/bin/env bash "$PAXPATH/platform.sh")"

#load xcb client
case "$env_distro" in
  *nixos*)
	env_xcb="$(nix path-info "$PAXPATH/xcb/")/bin/paxclient"
	;;
  *)
	. $PAXPATH/xcb/bin/activate
	env_xcb="paxclient"
	;;
esac


export BUILD_CC="$(command -v gcc)"
export BUILD_CXX="$(command -v g++)"
export BUILD_CFLAGS="-O2"
export BUILD_CPPFLAGS="-O2"

export HOST=arm-unknown-linux-gnueabi
export HOST_GLIBC=${HOST}2.13
CC=$HOST_GLIBC-gcc
CXX=$HOST_GLIBC-g++
export CC=$CC
export CXX=$CXX
export AS=$HOST-as
export AR=$HOST-ar
export LD=$HOST-ld
export NM=$HOST-nm
export STRIP=$HOST-strip
export RANLIB=${HOST}-ranlib
export BUILD=$env_arch-$env_platform
export TOOLCHAIN=$PAXPATH/toolchain
export PREFIX=$TOOLCHAIN/paxroot
export PATH=$TOOLCHAIN/bin:$TOOLCHAIN/sbin:$PATH
export LD_LIBRARY_PATH=$TOOLCHAIN/lib
export QEMU_LD_PREFIX=$TOOLCHAIN/$HOST_GLIBC/
export CFLAGS="-mcpu=arm1136j-s -O2 -fno-strict-aliasing -funroll-all-loops -ffunction-sections -fdata-sections --sysroot=$TOOLCHAIN/$HOST/lib -I$PREFIX/include"
export CXXFLAGS="$CFLAGS -fno-sized-deallocation"
export CPPFLAGS="-I$PREFIX/include"
export LDFLAGS="-L$TOOLCHAIN/$HOST/lib -L$TOOLCHAIN/$HOST_GLIBC/lib -L$PREFIX/lib -Wl,--gc-sections -Wl,-rpath,\$\$ORIGIN:\$\$ORIGIN/lib:/data/app/MAINAPP/lib:/mnt/sdcard/lib:/lib:/base/usr/lib -Wl,-rpath-link,$TOOLCHAIN/$HOST/lib -Wl,-rpath-link,$PREFIX/lib -s"
export CROSS_COMPILE_TRIPLET=$HOST
export CROSS_COMPILE_SYSTEM='linux'
export CROSS_COMPILE_ARCHITECTURE='arm'
export CROSS_COMPILE_GLIBCVER='2.13'
export CROSS_COMPILE_SYSROOT=$TOOLCHAIN/$HOST_GLIBC

export PKG_CONFIG=$(command -v pkg-config)
export PKG_CONFIG_LIBDIR="$PREFIX/lib/pkgconfig:$PREFIX/share/pkgconfig"
export PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig:$PREFIX/share/pkgconfig"
export ACLOCAL_PATH="$PREFIX/share/aclocal:$ACLOCAL_PATH"

#load the build helper directly by now, useful for some commands from there
. $PAXPATH/homebrew/build_helper.sh

#load xcb
if [ -f $PAXPATH/xcb/env.sh ]; then
	. $PAXPATH/xcb/env.sh
fi

echo "Welcome to the 370network PAX/ProlinOS build environment!"
