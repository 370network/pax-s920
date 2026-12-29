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
		#the /run directory can't be reconfigured, ffs
		sed -i.h 's|^avahi_runtime_dir="/run"|avahi_runtime_dir="/var/run"|' configure
		#this is currently an ugly solution to avahi looking for data in the build folder.. on the device.
		./configure --prefix=/data/app/MAINAPP/ --sysconfdir=/data/app/MAINAPP/etc --localstatedir=/data/app/MAINAPP/var --host=$HOST --with-distro=none --with-systemdsystemunitdir=no --disable-dbus --disable-glib --disable-gobject  --disable-gtk --disable-gtk3 --disable-qt3 --disable-qt4 --disable-qt5 --disable-python  --disable-mono --disable-monodoc --enable-libevent --disable-gdbm --disable-dbm --disable-stack-protector --with-avahi-user=MAINAPP --with-avahi-group=MAINAPP --localstatedir=/var --runstatedir=/var/run
		make -j$(nproc) install DESTDIR=$PREFIX
	fi
}

_packaging() {
	cp -P repo/avahi-daemon/.libs/avahi-daemon $PKG_BIN_DIR/
	cp -P repo/avahi-common/.libs/libavahi-common.so.3.5.4 $PKG_LIB_DIR/libavahi-common.so.3
	cp -P repo/avahi-core/.libs/libavahi-core.so.7.1.0 $PKG_LIB_DIR/libavahi-core.so.7
	mkdir -p $PKG_ETC_DIR/loki/
	mkdir -p $PKG_ETC_DIR/avahi/services
	cp -P avahi-daemon.conf $PKG_ETC_DIR/avahi/
	cp -P ssh.service $PKG_ETC_DIR/avahi/services
	ln -s /bin/avahi-daemon $PKG_ETC_DIR/loki/
}

build_header

build

package_init

packaging

package_create
