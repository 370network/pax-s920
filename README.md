# ProlinOS/PAX toolchain build environment - ProlinXtended
> [!NOTE]
> **Beware that, by using this toolchain, you are already more than well aware of all required pre-requisites like the root process or other dependencies.**
> 
> If not, please proceed by reading our ***comprehensive documentation*** by following this link: ***currently none, coming in 2027***
> 
> Alternatively, feel free to contact the main maintainer of this project: **@morciatka** on **Discord** or **Telegram**

An **All-In-One toolchain build environment** suite for use with the **PAX S920** *(or even other applicable)* payment terminals running the **ProlinOS** - **Pro**fessional POS Terminal OS based on **Lin**ux. The use of our SDK brings the OS to a more modular custom system called **ProlinXtended**.

### Sections
* [**Setup Instructions**](https://github.com/370network/pax-s920/edit/main/README.md#setup-instructions)
* [**Building and Installing Homebrew**](https://github.com/370network/pax-s920/edit/main/README.md#building-and-installing-homebrew)
* [**Homebrew Build Materials**](https://github.com/370network/pax-s920/edit/main/README.md#homebrew-build-materials)
* [**Credits**](https://github.com/370network/pax-s920/edit/main/README.md#credits)

# Setup Instructions
1. Get the repo by following one of these options
    1. **Clone the repo** using **`git clone https://github.com/370network/pax-s920/`**
    2. **Download** it from **[this link](https://github.com/370network/pax-s920/archive/refs/heads/main.zip)** and **unpack it**

 2. **Enter the toolchain folder** and continue with setup depending on your current operating system

## Android (Termux), Debian, Ubuntu, Fedora, Arch, Sailfish OS, openSUSE, FreeBSD and macOS
<details>
 
Our toolchain script includes **full support** for these systems/distributions, please proceed by running: 

```bash
./setup_toolchain.sh
```

 3. After this step finishes, please continue with **[Switching to the build environment](#switching-to-the-build-environment)**.
</details>



## Alpine and Nura (postmarketOS)
> [!IMPORTANT]
> **BASH is required for proper functionality of the next step!**
>
> Please install it using the **`apk add bash`** command if you wish to proceed.

<details>
 
Rest of the steps stays the same as for other distributions: 

```bash
./setup_toolchain.sh
```


 3. After this step finishes, please continue with **[Switching to the build environment](#switching-to-the-build-environment)**.
</details>

## NixOS
<details>
 
NixOS wants to be special, so let's let it be so. Just run:

```bash
nix-shell
# wait for it to finish without issues and then continue with
./setup_toolchain.sh
```

 3. After this step finishes, please continue with **[Switching to the build environment](#switching-to-the-build-environment)**.
</details>

## Windows
> [!WARNING]
> **The build environment on Windows is supported, but highly experimental!**

<details>  
  
To get working directly on **Windows**, just open the **`windows.bat`** batch script file. **The same applies for opening the build environment later on as well.**

**Beware:** You will have to run it **multiple times**, but it essentially combines everything the other systems need in an all in one solution.

 3. After this step finishes, please continue with **[Switching to the build environment](#switching-to-the-build-environment)**.
</details>

## Common for all other, otherwise unsupported, platforms
<details>
  
Make sure you have `gcc`, `python3`, `python3-venv`, `git`, `cmake`, `qemu-user-static` + devel libraries installed and or their equivalents. **See the `setup_toolchain.sh` file for the full list.**

**Beware:** You are *on your own** as other platforms do **not** get any higher level of support!

 3. After this step finishes, please continue with **[Switching to the build environment](#switching-to-the-build-environment)**.
</details>

# Switching to the build environment
Continue *(or start on your next session)* with
```bash
. ./env.sh
```

## Commands
In case you **install the full toolchain** suite with the **XCB client**, you are getting access to **additional commands** for ease of use.

It is assumed that you were already asked to input a way to talk to the desired device during the setup of the toolchain. The rest of the commands use this and are intended for eg. **manipulating with files** on your device, for example: **paxls**, **paxpull**, **paxpush**, as well as taking screenshots with **paxscreenshot**, showing the logcat logs with **paxlogcat**, blinking the device display with **paxblink** and more.

**You are recommended to see the whole command list, please do so and check: [The XCB Client Command List](https://github.com/370network/prolin-xcb-client#commands)**

# Building and Installing Homebrew
Most packages from this SDK are distributed using **our "official" package manager** app called **apkomat** which your device should or could have installed *(please consult the docs or ask your dealer for more information)*. This toolchain is **fully capable** of **generating packages** for the said package manager. We highly encourage you to **share** your community efforts with us, **by contributing** your ports, homebrew and new software with a **[Pull Request](https://github.com/370network/pax-s920/pulls)**!

In other cases, this is usually the **more advanced part** for those who really want to **build their own software**, which is also most likely the reason why you are setting up the toolchain.


## Building packages and homebrew
 1. Traverse into the **`homebrew`** folder

 2. Pick your **desired port or a package** by going into its directory (eg. **``**

 3. Run **`./build.sh`**.

You should eventually end up with a finalized **pkg_output folder** and also the **apk package** *(if your platform supports packaging tooling)*. If that's not the case then I advise you to **kindly report** the issue in a new **[Issues](https://github.com/370network/pax-s920/issues)** report.

## Installing packages and homebrew
If you are continuing from a built package, the recommended way usually would be to **follow the instructions on screen** depending on the way you desire to install the built package.

There are three possible ways of installing a package:
  1. Opening **apkomat**, picking your desired package/app and installing it either to the PAX itself or to the SD card in case you have one in the device.
  2. Pushing the **pkg_output** **directly** into the device using the commands after it finishes building. You can directly work with the built content.
  3. Pushing the **packaged apk file** to your own repository or directly to the device. **WARNING: Installing packages from the CLI is highly convoluted!**

## Homebrew Build Materials
Please **consult rest of the repository** for code usages for the parts of the payment terminals, we already include a bit of **reusable sample code** for this purpose that we made for our purposes.

### Additional Official Documents
See the **[pax-docs](https://github.com/370network/pax-s920/tree/main/pax-docs)** directory for more documentation, in case you wish to know more.

### Headers
We implemented **custom headers** for existing libraries or for additional functionality, which would be otherwise missing.

See the **[toolchain/paxroot/include](https://github.com/370network/pax-s920/tree/main/toolchain/paxroot/include)** directory for more

# Credits
This project wouldn't have been possible without the efforts of these people or scenes:
* **PAX** - For developing these hilariously amazing **ProlinOS** devices that are fun to research *(and they atleast don't run Android)*
* **[giulio @lsd-cat](https://github.com/lsd-cat)** - For writing the original python XCB Client and finding the exploit vectors
* **[SinDiKat](https://sindik.at)** - For graciously providing us with devices and the initial clues where to start
* **[Milan Babuljak](https://github.com/MilanBabuljak)** - Initial repo foundations, jumping on the research in 2024 and staying ever since
* **[Ion Agorria](https://github.com/IonAgorria)** - Loki research and mental support
* **[Leandro Friedrich](https://github.com/leandrofriedrich)** - Repo maintenance, packages and homebrew
* **[bulldozer](https://github.com/bulldozer548)** - Useful additions
* **[AmanoTeam](https://github.com/AmanoTeam)** - For developing the insanely helpful **[obggcc](https://github.com/AmanoTeam/obggcc)** gcc compiler suite.
* **[Richard Gráčik](https://github.com/TheMorc)** - Initial repo foundations, overall maintenance, tooling development and more
- *all other contributors who helped with indirect help, support or ideas* - your help was truly appreciated!

We shouldn't also forget:
- *developers of all packages and homebrew, credits to these are mentioned in each package's build script and resulting packages*

### **Our thanks goes to all of you!**
