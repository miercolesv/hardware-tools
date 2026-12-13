# ChromeOS hardware tools for Linux x86-64

This collection combines utilities from Google's DiagnoseMe project with two local builds and their sources. It targets Ubuntu 26.04 amd64. Keep the directory layout intact so launchers can find their libraries. No Docker or driver installation is needed for the examples below.

## First checks

Run these commands from the repository root as a regular user.

```bash
sha256sum --quiet -c SHA256SUMS
./bin/ft232r_prog --help
./bin/dfu-util --version
./bin/fw-updater --help
```

If Ubuntu reports missing libraries or venv support, install the relevant packages from Ubuntu.

```bash
sudo apt install python3-venv libusb-1.0-0 libcurl3t64-gnutls libjcat1 libjson-glib-1.0-0 libxmlb2
```

Only the three Dolos Python commands need the local environment. Setup uses bundled wheels offline for CPython 3.12, 3.13 or 3.14 on Linux x86-64.

```bash
bash setup-dolos.sh
./bin/doloscmd --help
./bin/dolos_load_battery --help
./bin/dolos_process_configs --help
```

## Contents

| Command under bin/ | Purpose | Origin |
| --- | --- | --- |
| ft232r_prog | FTDI FT232R EEPROM utility | Local build of version 1.25 |
| itecomdbgr | ITE IT8xxx2 embedded controller UART utility | Local build of ChromiumOS EC sources |
| doloscmd | Dolos device diagnostics and control | Google wheel |
| dolos_load_battery | Export Dolos battery data over FTDI or SSH | Google wheel |
| dolos_process_configs | Process battery configuration files | Google wheel |
| fw-updater | Dolos MSPM0G firmware utility | Google Rust build 0.1.0-247-8f6be81 |
| dfu-util | USB Device Firmware Upgrade utility | Debian 0.11 in the Google image |
| dfu-prefix, dfu-suffix, dfuse-pack | DFU file utilities | Debian dfu-util package |
| dfu-programmer | USB DFU for supported Atmel devices | Debian 0.6.1 in the Google image |
| fwupdtool | Standalone fwupd utility | Launcher for Google's fwupd 2.0.19 package |
| rtunicpg | Realtek USB Ethernet programming utility | Realtek 2.0.25.3 in Google's package and image |

The fwupdtool launcher extracts the bundled package to a temporary directory on each run, uses its private libraries and removes the directory afterward. It leaves Ubuntu's installed fwupd package alone. It still uses host services, devices and system paths. Some plugins or features may be unavailable. The standalone build excludes the fwupd service and fwupdmgr.

## Hardware precautions

The help examples do not program devices. Several tools can erase or permanently change hardware. Verify the chip, board revision, storage type and backup before a write. Do not assume that a flag such as /info makes a programming command read-only. Dolos and Servo tools target specific Google test hardware.

The original installer, start-diagnoseme launcher and Compose file are in optional/ for reference. Installing the station package can replace network drivers, configure DKMS and launch privileged Docker services. The launcher expects the installed station layout. Leave these files alone for individual utility use.

The Realtek driver sources in sources/r8152-2.21.4 and sources/r8152-2.21.4-linux7 are the vendor and Linux 7 variants respectively. The second includes a discovery helper that temporarily interrupts Ethernet. See its README.txt first. No kernel module is preinstalled. Realtek distributes rtunicpg here as a binary. The driver code is separate from the programmer.

## Verification and source

See [SOURCES.md](SOURCES.md) for revisions, licenses and build instructions. The manifest covers the distributed files except itself and the repository ignore file. USB device operations and firmware changes have not been tested with this bundle. The packaging environment ran Debian 13 on x86-64 with Python 3.12. It had no USB subsystem, so dfu-programmer printed its version and reported a libusb initialization error.
