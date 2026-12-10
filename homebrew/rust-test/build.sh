#!/usr/bin/env bash
# build.sh - Morc @ 370network
. $PAXPATH/homebrew/build_helper.sh

PKG_NAME="Rust test app"
PKG_DESC="testuvačka na rustoviny"
PKG_VER="0.0.00"
PKG_AUTHOR="370network"

#########
#this is the first rust package we will package
#this will be a lot of mess, I am not sure how it will go
#wish me luck

export RUSTUP_HOME="$PAXPATH/toolchain/rust"
export CARGO_HOME="$PAXPATH/toolchain/cargo"
export CROSS_GCC="$TOOLCHAIN/bin/$CC"
export CARGO_TARGET_ARM_UNKNOWN_LINUX_GNUEABI_LINKER="$CROSS_GCC"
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
	mkdir repo
	rustup run nightly cargo build -Z unstable-options -Z build-std --target arm-unknown-linux-gnueabi --release --artifact-dir=repo/
}


build_header

build

wont_package

echo "this is a test app, it may disappear in the future"
