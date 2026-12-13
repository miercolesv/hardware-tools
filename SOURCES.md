# Source and build notes

## Google packages

- [DiagnoseMe source snapshot](https://chromium.googlesource.com/chromiumos/platform/hwtools/diagnoseme/+/d4b846414d15c33e1b5706504d057eca7caee33a/) in sources/diagnoseme-d4b8464.tar.gz. This later source snapshot documents the project and may differ from the packaged station version. Its RPC server build file is also under provenance/.
- [Google APT package for DiagnoseMe 1.0.1792746882](https://us-apt.pkg.dev/projects/chromeos-hw-tools/pool/diagnoseme-deb/diagnoseme_1.0.1792746882_amd64_957ecb57a01027d4129d1285332be08f.deb) in optional/. The APT index entry is under provenance/. That package supplies the station scripts, the original r8152 source and the same rtunicpg binary as the container image. No source for the Realtek programmer was found in the distribution.
- The [Dolos source snapshot](https://chromium.googlesource.com/chromiumos/platform/dolos/+/8f6be8105c29a92b09a2032d4556dcfd23d0e0a9/) matches the Rust program's short revision. The Python wheels have version 0.1 and do not identify their exact source commit. The full archive is under sources/ with the relevant source directories also unpacked for browsing.
- [fwupd 2.0.19 source](https://github.com/fwupd/fwupd/releases/download/2.0.19/fwupd-2.0.19.tar.xz) is under sources/. See the fwupd-builder stage in provenance/Dockerfile.base for the standalone build flags.
- [Debian trixie sources](https://deb.debian.org/debian/pool/main/) for dfu-programmer, dfu-util, libftdi and libusb 0.1 are under sources/debian/ with their packaging files. Extract each with dpkg-source -x followed by the appropriate .dsc filename. See provenance/debian-source-records.txt for checksums.
- Python dependency sources from PyPI and the PyFtdi GitHub tag are under sources/python/. See provenance/python-sources.txt for their download URLs and SHA-256 digests. The wheels under python/wheels/ were checked against hashes from the Google image.

The pinned Google OCI image is

```text
us-docker.pkg.dev/chromeos-hw-tools/diagnoseme/server@sha256:45a91b5286d786babf7cebfb692dafafde3dd566e35a71522ac337bad81b6060
```

See provenance/oci-manifest.json for the layer digests. Counting from zero, layers 13 and 14 supply DFU tools, 16 supplies the fwupd package, 20 supplies rtunicpg, 27 supplies fw-updater and 29 and 30 supply Dolos wheels.

## Local builds

The [FT232R source mirror](https://github.com/kiwitea/ft232r_prog/tree/e440b2b9a760d20d3eb21ce747b4cffa174dbd4c) provides version 1.25. The [ChromiumOS EC source](https://chromium.googlesource.com/chromiumos/platform/ec/+/7b199d4f080e2d35cec41a71a206dfb813c0c616/util/) supplies the three ITE source files pinned by DiagnoseMe. These two binaries were built locally. The shell launchers and offline setup script are also local additions.

To rebuild both from the repository root on Debian 13 amd64, use build-essential, libftdi-dev and libusb-dev. The included FTDI runtime uses libftdi1 0.20-4+b2 and libusb-0.1-4 2:0.1.12-35+b1. The build directory keeps the original binaries intact.

```bash
mkdir -p build/bin build/lib
cp -r lib/ftdi build/lib/
gcc -O2 -Wall -s -Wl,-rpath,'$ORIGIN/../lib/ftdi',--disable-new-dtags \
  -o build/bin/ft232r_prog sources/ft232r_prog/ft232r_prog.c -lftdi -lusb
g++ -O2 -Wall -s -Isources/itecomdbgr -o build/bin/itecomdbgr \
  sources/itecomdbgr/itecomdbgr.cc sources/itecomdbgr/uart_utils.cc
```

The Linux 7 driver variant adds a conditional linux/hex.h include, a build-only Makefile and a scan helper. Its C and header files correspond to [this r8152 revision](https://github.com/wget/realtek-r8152-linux/tree/9ff8b9d961f3927a211a25b187c749daf0769318).

Each component retains its own licensing terms. See docs/, the source trees, archives, wheels and package metadata. Inclusion in this private collection grants no additional redistribution rights.
