RTL8156 USB discovery on Ubuntu 7.0, x86-64

This package builds the vendor r8152 driver for a temporary rtunicpg /s
test. It contains source only. The utility is a separate download.
Use a local terminal. Dock Ethernet will disconnect during the test.
Close any network transfers first. Disconnect other r8152 devices.
There are no EEPROM, flash or eFuse programming commands in the helper.

From the extracted driver directory, as your regular user

    sha256sum -c SHA256SUMS
    sudo apt install build-essential linux-headers-$(uname -r) ethtool mokutil
    make
    ./scan.sh /full/path/to/rtunicpg-x86_64

Use the rtunicpg 2.0.25.3 binary from the previously supplied Linux
archive. The script checks the binary digest before invoking sudo.
It asks before unloading r8152 and checks the newly bound driver version.
It attempts to restore the installed module on exit, including on scan
errors. It makes no on-disk changes to drivers, DKMS or boot settings.
If Ethernet fails to return, reboot or run sudo modprobe r8152 if the
module is absent. Rebooting restores the installed driver even if the
helper was killed and left the temporary driver loaded.

With Secure Boot enabled the new module needs a signature from a key
already trusted by the running kernel. The helper stops before swapping
an unsigned module on systems reporting Secure Boot. Do not disable
Secure Boot for this test. If the driver is in use, do not force removal.

Source and build notes

The original GPL-2.0-only r8152 v2.21.4 sources came from the same
Google ChromeOS DiagnoseMe 1.0.1792746882 package as rtunicpg.
A Linux 7.0 conditional include of linux/hex.h was added to r8152.c
on 2026-12-13. Both C and header files match this revision byte for byte
https://github.com/wget/realtek-r8152-linux/tree/9ff8b9d961f3927a211a25b187c749daf0769318
The replacement Makefile only builds or cleans. The vendor installation
target and DKMS configuration are omitted. The module compiled against
Ubuntu 7.0.0-48-generic headers with GCC 14 in a separate environment.
It was not loaded or tested against a physical adapter. Build locally
so that the kernel release and compiler match your installed system.
