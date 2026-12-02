#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="avahi"
PKG_DESC="Device discovery via the mDNS/DNS-SD protocol"
PKG_VER="0.8"
PKG_AUTHOR="Lennart Poettering, Trent Lloyd et al"
PKG_LICENSE="LGPL-2.1-or-later"
PKG_URL="https://avahi.org"
PKG_DEPENDS="libexpat libdaemon"

build_dependency "libexpat"
build_dependency "libdaemon"
build_dependency "libevent"

_build() {
	if [ ! -f $PKG_NAME-$PKG_VER.tar.gz ]; then
		curl -o $PKG_NAME-$PKG_VER.tar.gz -L -O https://avahi.org/download/$PKG_NAME-$PKG_VER.tar.gz
	fi
	
	if [ ! -d repo ]; then
		tar -xf $PKG_NAME-$PKG_VER.tar.gz
		mv $PKG_NAME-$PKG_VER repo
	fi

	if [ ! -f repo/avahi-daemon/.libs/avahi-daemon ]; then
		cd repo
		#this is currently an ugly solution to avahi looking for data in the build folder.. on the device.
		./configure --prefix=/data/app/MAINAPP/ --sysconfdir=/data/app/MAINAPP/etc --localstatedir=/data/app/MAINAPP/var --host=$HOST --with-distro=none --with-systemdsystemunitdir=no --disable-dbus --disable-glib --disable-gobject  --disable-gtk --disable-gtk3 --disable-qt3 --disable-qt4 --disable-qt5 --disable-python  --disable-mono --disable-monodoc --enable-libevent --disable-gdbm --disable-dbm --disable-stack-protector --with-avahi-user=MAINAPP --with-avahi-group=MAINAPP
		make -j$(nproc) install DESTDIR=$PREFIX
	fi
}

_packaging() {
	#the chaos continues here as well, if you figure out a way how to fix it, please do so
	cp -P $PREFIX/data/app/MAINAPP/sbin/avahi-daemon $PKG_BIN_DIR/
	cp -P $PREFIX/data/app/MAINAPP/lib/libavahi-common.so $PKG_LIB_DIR/
	cp -P $PREFIX/data/app/MAINAPP/lib/libavahi-common.so.3 $PKG_LIB_DIR/
	cp -P $PREFIX/data/app/MAINAPP/lib/libavahi-common.so.3.5.4 $PKG_LIB_DIR/
	cp -P $PREFIX/data/app/MAINAPP/lib/libavahi-core.so $PKG_LIB_DIR/
	cp -P $PREFIX/data/app/MAINAPP/lib/libavahi-core.so.7 $PKG_LIB_DIR/
	cp -P $PREFIX/data/app/MAINAPP/lib/libavahi-core.so.7.1.0 $PKG_LIB_DIR/
	mkdir -p $PKG_BASE_DIR/etc/avahi/services
	cp -P avahi-daemon.conf $PKG_BASE_DIR/etc/avahi/
	cp -P ssh.service $PKG_BASE_DIR/etc/avahi/services
}

build_header

build

package_init

packaging

package_create
