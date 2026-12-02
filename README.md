# ProlinOS/PAX toolchain build environment
> [!NOTE]
> **Beware that, by using this toolchain, you are already more than well aware of all required pre-requisites like the root process or other dependencies.**
>
> If not, please proceed by reading our docs by following this link: ***currently none, coming soon*** 

An **All-In-One toolchain build environment** suite for use with the **PAX S920** *(or even other applicable)* payment terminals running the **ProlinOS** Linux-based operating systen.


## Setup Instructions
 1. **Get the repo by following one of these options**
* **Clone the repo using `git clone https://github.com/370network/pax-s920/`**

  or
  
* **Download it from [this link](https://github.com/370network/pax-s920/archive/refs/heads/main.zip) and unpack it**

 2. **Enter the toolchain folder and continue with setup depending on your current operating system:**

### Android (Termux), Debian, Ubuntu, Fedora, Alpine, Nura (postmarketOS), Arch, Sailfish OS, openSUSE, FreeBSD and macOS
<details>
Our toolchain script includes **full support** for these systems/distributions, please proceed by running: 

```bash
./setup_toolchain.sh
```

 3. **After this continue with [Switching to the build environment](#switching-to-the-build-environment).**
</details>

### NixOS
<details>
NixOS wants to be special, so let's let it be so. Just run:

```bash
nix-shell
# wait for it to finish without issues and then continue with
./setup_toolchain.sh
```

 3. **After this continue with [Switching to the build environment](#switching-to-the-build-environment).**
</details>

### Windows
> [!WARNING]
> **The build environment on Windows is supported, but highly experimental!**

<details>  
  
To get working directly on **Windows**, just open the **`windows.bat`** batch script file. **The same applies for opening the build environment later on as well.**

**Beware:** You will have to run it **multiple times**, but it essentially combines everything the other systems need in an all in one solution.

 3. **After this continue with [Switching to the build environment](#switching-to-the-build-environment).**
</details>

### Common for all other unsupported platforms
<details>
  
Make sure you have `gcc`, `python3`, `python3-venv`, `git`, `cmake`, `qemu-user-static` + devel libraries installed and or their equivalents. **See the `setup_toolchain.sh` file for the full list.**

**Beware:** You are *on your own** as other platforms do **not** get any higher level of support!

 3. **After this continue with [Switching to the build environment](#switching-to-the-build-environment).**
</details>

## Switching to the build environment
Continue *(or start on your next session)* with
```bash
. ./env.sh
```

## Commands
In case you **install the full toolchain** suite with the **XCB client**, you are getting access to **additional commands** for ease of use.

These commands are intended for **manipulating with files** on your device, for example: **paxls**, **paxpull**, **paxpush**

**To see the whole command list, please check: [The XCB Client Command List](https://github.com/370network/prolin-xcb-client#commands)**

## Building and Installing Homebrew
This is usually the **more advanced part** for those who really want to **build their own software**, which is also most likely the reason why you are setting up the toolchain.

Most packages are distributed using **our package manager** which your device should or could have installed *(please consult the docs or ask your dealer for more information)*. This toolchain is fully capable of generating packages for the said package manager. We highly encourage you to share your community efforts with us, contribute your ports and new software with a [Pull Request](https://github.com/370network/pax-s920/pulls)!

~~for others there's the official way of distributing packages using the handy app package manager download using the homebrew downloader~~ (coming soon until the end of the year 2026)

### Building packages and homebrew
 1. **Traverse into the `homebrew` folder**

 2. **Pick your desired port by going into its directory**

 3. **Run `./build.sh`.**

You should eventually end up with a finalized **pkg_output folder** and also the **apk package** *(if your platform supports packaging tooling)*.

### Installing packages and homebrew
The recommended way usually is to **follow the instructions on screen** depending on the way you desire to install the built package.

## Homebrew Build Materials
Please **consult rest of the repository** for code usages for the parts of the payment terminals, we already include a bit of **reusable sample code** for this purpose.

### Additional Official Documents
See the [pax-docs](https://github.com/370network/pax-s920/tree/main/pax-docs) directory for more.

### Headers
We implemented **custom headers** for existing libraries or for additional functionality, which would be otherwise missing.

See the [toolchain/paxroot/include](https://github.com/370network/pax-s920/tree/main/toolchain/paxroot/include) directory for more
