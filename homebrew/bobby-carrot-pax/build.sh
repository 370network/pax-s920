#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="Bobby Carrot PAX"
PKG_DESC="Zajac na PAXa"
PKG_VER="0.1.1"
PKG_AUTHOR="Adam @ 370network"
PKG_DEPENDS="SDL2 SDL2_image SDL2_gfx"
PKG_ISAPP=1

build_dependency "SDL2"
build_dependency "SDL2_image"
build_dependency "SDL2_gfx"

#########
#this is the first rust package we will package
#this will be a lot of mess, I am not sure how it will go
#wish me luck

export RUSTUP_HOME="$PAXPATH/toolchain/rust"
export CARGO_HOME="$PAXPATH/toolchain/cargo"

#thanks nura for noticing that not all distributions have rustup
if ! command -v rustup >/dev/null 2>&1; then
    rustup-init -y --no-modify-path
    export PATH="$CARGO_HOME/bin:$PATH"
fi

export CROSS_GCC="$TOOLCHAIN/bin/$CC"
export CARGO_TARGET_ARM_UNKNOWN_LINUX_GNUEABI_LINKER="$CROSS_GCC"
export CARGO_ENCODED_RUSTFLAGS="-C$(printf '\037')link-args=$LDFLAGS -nostartfiles"
export CARGO_TARGET_DIR="$CARGO_HOME"
export CARGO_BUILD_BUILD_DIR="$CARGO_HOME"

rustup which cargo
rustup toolchain install nightly --profile minimal
rustup component add rust-src --toolchain nightly

RUST_TOOLS="$(rustup run nightly rustc --print sysroot)"
RUST_SRC="$RUST_TOOLS/lib/rustlib/src/rust"
export PATH="$RUST_TOOLS/bin:$PATH"

cp -f handler_signal.rs "$RUST_SRC/library/std/src/sys/pal/unix/stack_overflow/handler_signal.rs"
########

_build() {
	if [ ! -d repo ]; then
		git clone https://github.com/370network/bobby-carrot-pax --depth 1 repo
	fi

	if [ ! -f test ]; then
		cd repo/rust-sdl2
		rustup run nightly cargo build -Z unstable-options -Z build-std --target arm-unknown-linux-gnueabi --release --artifact-dir=.
	fi
}


build_header

build

package_init

_packaging() {
	cp icon.png $PKG_APP_DIR
	cp repo/rust-sdl2/libbobby_carrot.so $PKG_APP_DIR/$_pkg_name.so
}

packaging

package_create
