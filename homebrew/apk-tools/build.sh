#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="libapk"
PKG_DESC="Alpine Package Keeper - library"
PKG_VER="3.0.9-r0"
PKG_AUTHOR="Alpine Linux Project & Morc <morc@370.network>"
PKG_LICENSE="GPL-2.0-only"
PKG_URL="https://gitlab.alpinelinux.org/alpine/apk-tools"

build_dependency "openssl"
build_dependency "zlib"

_build() {
	git clone https://github.com/alpinelinux/apk-tools.git repo

	build_apply_all_patches "repo"

	for lua_ver in lua lua5.6 lua5.5 lua5.4 lua5.3 lua5.2 lua5.1; do
		if command -v "$lua_ver" >/dev/null 2>&1; then
			lua_bin=$(command -v "$lua_ver")
			_pkg_log_info "Found $lua_ver"
			break
		fi
	done

	if [ ! -f repo/build/src/libapk.so.3.0.0 ]; then
		cd repo
		meson setup build --cross-file $PAXPATH/homebrew/build_helper.meson --prefix=$PREFIX --buildtype=plain
		meson configure build -Dminimal=true -Ddefault_library=shared -Dcrypto_backend=openssl -Durl_backend=libfetch -Dhelp=enabled -Ddocs=disabled -Dlua=disabled -Dpython=disabled -Dtests=disabled -Dzstd=disabled -Dlua_bin="$lua_bin"
		ninja -C build install
		cd ..
	fi
}

build_header

build

#libapk
PKG_TAGS="critical" #it's actually critical as we do not want users to uninstall it

package_init

_packaging() {
	cp $PREFIX/lib/libapk.so $PKG_LIB_DIR/libapk.so.3.0.0
}

packaging

package_create



#apk cli tool
PKG_NAME="apk-tools"
PKG_DESC="Alpine Package Keeper - cli utility"
PKG_DEPENDS="libapk"
PKG_TAGS=""
package_init

_packaging() {
	cp $PREFIX/bin/apk $PKG_BIN_DIR/
}

packaging

package_create
