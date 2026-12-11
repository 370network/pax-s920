#!/usr/bin/env bash
# setup_toolchain.sh - Morc @ 370network
# 2nd revision | 2026

echo "=================="
echo "370network paxdevs"
echo "=   toolchain    ="
echo "=================="


echo ""
echo "[*] System info:"
eval "$(/usr/bin/env bash platform.sh)"
echo "$env_platform $env_distro on $env_arch"

check_package_dpkg(){
	PKG_OK=$(dpkg-query -W --showformat='${Status}\n' $1|grep "install ok installed")
	if [ "" = "$PKG_OK" ]; then
		echo "[-] $1 missing. installing $1..."
		sudo apt-get -qq --yes install $1
	else
		echo "[+] $1 installed"
	fi
}

check_package_apk(){
	if ! printf '%s\n' "$package_generate_list" | grep -Fxq "$1"; then
		echo "[-] $1 missing. installing $1..."
		sudo apk add -q $1 --no-interactive
	else
		echo "[+] $1 installed"
	fi
}

check_package_rpmdnf(){
	if ! printf '%s\n' "$package_generate_list" | grep -Fxq "$1"; then
		echo "[-] $1 missing. installing $1..."
		sudo dnf install $1 -q -y
	else
		echo "[+] $1 installed"
	fi
}

check_package_brew(){
	grep_arg="${2:- -Fqx}"
	if ! printf '%s\n' "$package_generate_list" | grep $grep_arg "$1"; then
		echo "[-] $1 missing. installing $1..."
		brew install $1 -q -f
	else
		echo "[+] $1 installed"
	fi
}

check_package_pacman(){
	if ! printf '%s\n' "$package_generate_list" | grep -Fxq "$1"; then
		echo "[-] $1 missing. installing $1..."
		pacman -Sy $1 --quiet --noconfirm
	else
		echo "[+] $1 installed"
	fi
}

check_package_rpmpkcon(){
	if ! printf '%s\n' "$package_generate_list" | grep -Fxq "$1"; then
		echo "[-] $1 missing. Installing $1..."
		pkcon install -y --noninteractive "$1" > /dev/null 2>&1
	else
		echo "[+] $1 installed"
	fi
}

check_package_zypper(){
        if ! printf '%s\n' "$package_generate_list" | grep -Fxq "$1"; then
                echo "[-] $1 missing. Installing $1..."
                zypper --non-interactive install --no-confirm "$1" > /dev/null 2>&1
        else
                echo "[+] $1 installed"
        fi
}

check_package_bsdpkg(){
        if ! printf '%s\n' "$package_generate_list" | grep -Fxq "$1"; then
                echo "[-] $1 missing. Installing $1..."
                pkg install -y "$1" > /dev/null 2>&1
        else
                echo "[+] $1 installed"
        fi
}


echo ""
echo "[*] Distro/system specific package checkup!"
if [[ "$env_distro" = *"debian"* || "$env_distro" = *"ubuntu"* ]]; then
	check_package_dpkg "python3-venv"
	check_package_dpkg "pkg-config"
	check_package_dpkg "build-essential"
	check_package_dpkg "git"
	check_package_dpkg "qemu-user-static"
	check_package_dpkg "cmake"
	check_package_dpkg "m4"
	check_package_dpkg "autoconf"
	check_package_dpkg "libarchive-tools"
	check_package_dpkg "gcc"
	check_package_dpkg "meson"
	check_package_dpkg "rustup"
	check_package_dpkg "patchelf"
	check_package_dpkg "bison"
	check_package_dpkg "lua5.4"
	check_package_dpkg "gettext"
elif [[ "$env_distro" = *"nura"* || "$env_distro" = *"postmarketos"* || "$env_distro" = *"alpine"* ]]; then
	echo "Getting apk package list..."
	package_generate_list=$(apk info)
	check_package_apk "curl"
	check_package_apk "git"
	check_package_apk "m4"
	check_package_apk "autoconf"
	check_package_apk "automake"
	check_package_apk "cmake"
	check_package_apk "build-base"
	check_package_apk "pkgconf"
	check_package_apk "py3-pip"
	check_package_apk "libarchive-tools"
	check_package_apk "gcc"
	check_package_apk "meson"
	check_package_apk "rustup"
	check_package_apk "patchelf"
	check_package_apk "bison"
	check_package_apk "lua"
	check_package_apk "gettext"
elif [[ "$env_distro" = *"fedora"* ]]; then
	echo "Getting rpm package list..."
	package_generate_list=$(rpm -qa --qf '%{NAME}\n')
	check_package_rpmdnf "python3"
	check_package_rpmdnf "python3-pip"
	check_package_rpmdnf "gcc"
	check_package_rpmdnf "cmake"
	check_package_rpmdnf "m4"
	check_package_rpmdnf "automake"
	check_package_rpmdnf "make"
	check_package_rpmdnf "gcc-c++"
	check_package_rpmdnf "openssl"
	check_package_rpmdnf "bsdtar"
	check_package_rpmdnf "meson"
	check_package_rpmdnf "rustup"
	check_package_rpmdnf "patchelf"
	check_package_rpmdnf "bison"
	check_package_rpmdnf "lua"
	check_package_rpmdnf "gettext"
elif [[ "$env_platform" = *"darwin"* ]]; then
	echo "Getting homebrew package list..."
	package_generate_list=$(brew list -1)
	check_package_brew "libarchive"
	check_package_brew "bash"
	check_package_brew "m4"
	check_package_brew "autoconf"
	check_package_brew "automake"
	check_package_brew "cmake"
	check_package_brew "pkgconf"
	check_package_brew "gcc"
	check_package_brew "python@3" "-q"
	check_package_brew "meson"
	check_package_brew "rustup"
	check_package_brew "patchelf"
	check_package_brew "bison"
	check_package_brew "lua"
	check_package_brew "gettext"
elif [ "$env_distro" == "msys2" ]; then
	echo "Getting pacman package list..."
	package_generate_list=$(pacman -Q | awk '{print $1}')
	check_package_pacman "git"
	check_package_pacman "bsdtar"
	check_package_pacman "python"
	check_package_pacman "gcc"
	check_package_pacman "make"
	check_package_pacman "cmake"
	check_package_pacman "automake-wrapper"
	check_package_pacman "autoconf-wrapper"
	check_package_pacman "pkgconf"
	check_package_pacman "m4"
	check_package_pacman "openssl"
	check_package_pacman "bison"
	check_package_pacman "meson"
	check_package_pacman "lua"
	check_package_pacman "gettext"
	check_package_pacman "mingw-w64-rustup"
	#build patchelf
	git clone https://github.com/NixOS/patchelf cache/patchelf
	cd cache/patchelf
	mkdir build
	cd build
	cmake .. -GNinja
	ninja all
	sudo ninja install
elif [ "$env_distro" == "arch" ]; then
        echo "Getting pacman package list..."
	package_generate_list=$(pacman -Q | awk '{print $1}')
        check_package_pacman "git"
        check_package_pacman "libarchive"
        check_package_pacman "python"
        check_package_pacman "gcc"
        check_package_pacman "make"
        check_package_pacman "cmake"
        check_package_pacman "automake"
        check_package_pacman "autoconf"
        check_package_pacman "pkgconf"
        check_package_pacman "openssl"
        check_package_pacman "meson"
        check_package_pacman "rustup"
        check_package_pacman "patchelf"
        check_package_pacman "bison"
        check_package_pacman "lua"
        check_package_pacman "gettext"
elif [ "$env_distro" == "sailfishos" ]; then
	echo "Getting rpm package list..."
	package_generate_list=$(rpm -qa --qf '%{NAME}\n')
	check_package_rpmpkcon "git"
	check_package_rpmpkcon "bsdtar"
	check_package_rpmpkcon "make"
	check_package_rpmpkcon "cmake"
	check_package_rpmpkcon "automake"
	check_package_rpmpkcon "autoconf"
	check_package_rpmpkcon "pkgconf"
	check_package_rpmpkcon "m4"
	check_package_rpmpkcon "gcc"
	check_package_rpmpkcon "meson"
	check_package_rpmpkcon "rustup"
	check_package_rpmpkcon "patchelf"
	check_package_rpmpkcon "bison"
	check_package_rpmpkcon "lua"
	check_package_rpmpkcon "gettext"
elif [[ "$env_distro" = *"opensuse"* ]]; then
	echo "Getting rpm package list..."
	package_generate_list=$(rpm -qa --qf '%{NAME}\n')
	check_package_zypper "git"
	check_package_zypper "bsdtar"
	check_package_zypper "make"
	check_package_zypper "cmake"
	check_package_zypper "automake"
	check_package_zypper "autoconf"
	check_package_zypper "pkgconf"
	check_package_zypper "m4"
	check_package_zypper "gcc"
	check_package_zypper "python3"
	check_package_zypper "meson"
	check_package_zypper "rustup"
	check_package_zypper "patchelf"
	check_package_zypper "bison"
	check_package_zypper "lua"
	check_package_zypper "gettext-tools"
elif [[ "$env_distro" = *"freebsd"* ]]; then
	echo "Getting pkg package list..."
	package_generate_list=$(pkg query "%n")
	check_package_bsdpkg "git"
	check_package_bsdpkg "cmake"
	check_package_bsdpkg "automake"
	check_package_bsdpkg "autoconf"
	check_package_bsdpkg "pkgconf"
	check_package_bsdpkg "m4"
	check_package_bsdpkg "gcc"
	check_package_bsdpkg "python3"
	check_package_bsdpkg "meson"
	check_package_bsdpkg "rustup-init"
	check_package_bsdpkg "patchelf"
	check_package_bsdpkg "bison"
	check_package_bsdpkg "lua55"
	check_package_bsdpkg "gettext"
elif [[ "$env_distro" = *"Android"* ]]; then
        echo "Getting pkg package list..."
        package_generate_list=$(pkg query "%n")
        check_package_bsdpkg "git"
        check_package_bsdpkg "bsdtar"
        check_package_bsdpkg "cmake"
        check_package_bsdpkg "automake"
        check_package_bsdpkg "autoconf"
        check_package_bsdpkg "pkgconf"
        check_package_bsdpkg "m4"
        check_package_bsdpkg "python3"
        check_package_bsdpkg "bison"
        check_package_bsdpkg "patchelf"
        check_package_bsdpkg "lua55"
        check_package_bsdpkg "tur-repo"
        check_package_bsdpkg "gcc-14"
        check_package_bsdpkg "gettext"
	pip install meson
elif [[ "$env_distro" = *"nixos"* ]]; then
	echo "Package dependencies have been already handled by nix-shell, continuing..."
elif [ "$env_distro" == "generic" ]; then
	echo "Running an unidentified distro, skipping checks..."
fi


echo ""
echo "[*] Cache setup!"
if [ ! -d cache ]; then
    echo "Cache directory create..."
    mkdir cache
else
	echo "Cache already exists, continuing"
fi


patch_toolchain_nixos(){
	for toolchain_file in $1; do
		echo "patching file: $toolchain_file to use $(cat $NIX_CC/nix-support/dynamic-linker) as interpreter"
		patchelf "$toolchain_file" > /dev/null 2>&1 || continue
        patchelf --set-interpreter $(cat $NIX_CC/nix-support/dynamic-linker) "$toolchain_file" || true
	done
}

gcc_ver=15

echo ""
echo "[*] GCC $gcc_ver Toolchain setup!"
if [[ "$env_platform" = "mingw32" ]]; then
	toolchain_type="-w64-"
	toolchain_extension="zip"
else
	toolchain_type="-unknown-"
	toolchain_extension="tar.xz"
fi

if [ ! -f cache/toolchain.$toolchain_extension ]; then
	echo "GCC Toolchain cache download"
	curl -o cache/toolchain.$toolchain_extension -L -O https://github.com/AmanoTeam/obggcc/releases/download/gcc-$gcc_ver/$env_arch$toolchain_type$env_platform.$toolchain_extension
else
	echo "GCC Toolchain cache already exists, continuing"
fi

if [ ! -d toolchain/bin ]; then
	echo "GCC $gcc_ver Toolchain unpack..."
	bsdtar -xf cache/toolchain.$toolchain_extension --strip-components=1 -C $PWD/toolchain \
		obggcc/bin obggcc/build obggcc/lib obggcc/libexec obggcc/usr obggcc/arm-unknown-linux-gnueabi obggcc/arm-unknown-linux-gnueabi2.13

	sync
	sleep 1

	echo "GCC Toolchain cleanup [1/4]"
	rm -rf toolchain/libexec/gcc/*gnueabihf*
	rm -rf toolchain/libexec/gcc/aarch64*
	rm -rf toolchain/libexec/gcc/x86_64*
	rm -rf toolchain/libexec/gcc/i386*

	echo "GCC Toolchain cleanup [2/4]"
	rm -rf toolchain/lib/gcc/*gnueabihf*
	rm -rf toolchain/lib/gcc/aarch64*
	rm -rf toolchain/lib/gcc/x86_64*
	rm -rf toolchain/lib/gcc/i386*

	echo "GCC Toolchain cleanup [3/4]"
	rm -rf toolchain/bin/*gnueabihf*
	rm -rf toolchain/bin/aarch64*
	rm -rf toolchain/bin/x86_64*
	rm -rf toolchain/bin/i386*

	echo "GCC Toolchain cleanup [4/4]"
	for toolchain_file in toolchain/bin/arm-*; do
		if [[ -f "$toolchain_file" && "$toolchain_file" != *2.13* && "$toolchain_file" != *gnueabi-* ]]; then
			cleanup_target="${dir#toolchain/}"
			#echo "$toolchain_file"
			rm -rf $toolchain_file
		fi
	done

	if [[ "$env_distro" = *"nixos"* ]]; then
		echo "Patching Toolchain to run on NixOS"
		patch_toolchain_nixos "toolchain/bin/*"
		patch_toolchain_nixos "toolchain/libexec/gcc/arm-unknown-linux-gnueabi/$gcc_ver/*"
		patch_toolchain_nixos "toolchain/libexec/gcc/arm-unknown-linux-gnueabi/$gcc_ver/install-tools/*"
		patch_toolchain_nixos "toolchain/libexec/gcc/arm-unknown-linux-gnueabi/$gcc_ver/plugin/*"
		patch_toolchain_nixos "toolchain/arm-unknown-linux-gnueabi/bin/*"
	fi

	#echo "GCC Toolchain linking"
	#ln -s $PWD/toolchain/bin/arm-unknown-linux-gnueabi-as toolchain/bin/as

	echo "GCC Shebang fix"
	if [ "$env_platform" == "apple-darwin" ]; then
		sed -i '' "s|bin\/bash|usr\/bin\/env bash|" toolchain/bin/arm-unknown-linux-gnueabi2.13-pkg-config
	else
		sed -i "s|bin\/bash|usr\/bin\/env bash|" toolchain/bin/arm-unknown-linux-gnueabi2.13-pkg-config
	fi
else
	echo "GCC Toolchain already unpacked, continuing"
fi


echo ""
echo "[*] GCC $gcc_ver Toolchain libs!"
if [ ! -f cache/lib.tar.gz ]; then
	echo "GCC Toolchain lib cache download"
	curl -o cache/lib.tar.gz -L -O https://forum.370.network/download/file.php?id=982
else
	echo "GCC Toolchain lib cache already exists, continuing"
fi

if [ ! -f toolchain/arm-unknown-linux-gnueabi/lib/libosal.so ]; then
	echo "GCC Toolchain lib unpack..."
	bsdtar -xf cache/lib.tar.gz -C $PWD/toolchain/arm-unknown-linux-gnueabi/lib
else
	echo "GCC Toolchain lib already unpacked, continuing"
fi

echo ""
echo "[*] Packaging tools setup!"
if [[ ! "$env_platform" == *"linux"* ]]; then
	#freebsd and macOS hopefully soon :P
	echo "Packaging tools are currently not supported on this platform!"
else
	if [ ! -f cache/apk-tools.apk ]; then
        	echo "Packaging tools cache download"
		if [ "$env_arch" == "armv6" ]; then #stubborn annoying arm naming schemes
			$env_arch="armhf"
		fi
        	curl -o cache/apk-tools.apk -L -O https://dl-cdn.alpinelinux.org/alpine/latest-stable/main/$env_arch/apk-tools-static-3.0.11-r0.apk
	else
        	echo "Packaging tools cache already exists, continuing"
	fi

	if [ ! -f $PWD/toolchain/sbin/apk.static ]; then
                echo "Packaging tools unpack..."
		bsdtar -xf cache/apk-tools.apk -C $PWD/toolchain/
        else
                echo "Packaging tools already unpacked, continuing"
        fi
fi

echo ""
echo "[*] XCB submodule setup!"
git submodule update --init --recursive

setup_xcb(){
	if [[ "$env_distro" = *"nixos"* ]]; then
		echo "XCB client NixOS build"
		nix build xcb/
	else
		echo "XCB client setup"
		python3 -m venv xcb
		cd xcb/
		source ./bin/activate
		python3 -m pip install .
	fi
}

echo ""
echo "[*] XCB pre-configuration!"
if [ ! -f xcb/bin/activate ]; then
	setup_xcb
else
	echo "XCB resetting pre-configuration"
	rm -rf xcb/pyenv.cfg xcb/lib xcb/bin xcb/include
	setup_xcb
fi

echo ""
echo "[*] Finish!"
echo "Initial setup done!"
echo "In case of errors, please use your eyes and read. Continue by opening https://github.com/370network/pax-s920/issues and report problems."
