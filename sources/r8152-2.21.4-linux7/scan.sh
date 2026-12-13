#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Temporary driver swap for one 0bda:8156. Only /s is passed to the utility.
set -euo pipefail
export LC_ALL=C
die() { echo "$*" >&2; exit 1; }
[[ $EUID -ne 0 ]] || die 'Run as your regular user. The helper calls sudo when needed.'
[[ -z ${SSH_CONNECTION:-} && -z ${SSH_TTY:-} ]] || die 'Use a local terminal. Ethernet will disconnect.'
[[ $# == 1 ]] || die 'Usage: ./scan.sh /path/to/rtunicpg-x86_64'
pg=$(realpath -- "$1")
cd -- "$(dirname -- "$0")"
[[ -x $pg && -f $pg ]] || die 'Missing or non-executable rtunicpg binary.'
[[ $(sha256sum < "$pg" | cut -d' ' -f1) == f302f6f1c68b0a3f7ca68a95fe1649006853335414d4b648d1f449f405f562a0 ]] || die 'Expected the verified DiagnoseMe rtunicpg 2.0.25.3 binary.'
[[ -f r8152.ko ]] || die 'Run make here first.'
[[ $(modinfo -F vermagic ./r8152.ko) == "$(uname -r) "* ]] || die 'Build the module against the running kernel.'
[[ $(modinfo -F version ./r8152.ko) == v2.21.4* ]] || die 'Unexpected module version.'
[[ $(modinfo -n r8152) == */kernel/drivers/net/usb/r8152.ko* ]] || die 'A stock driver was not found on disk. Stopping.'
if [[ -d /sys/firmware/efi ]]; then
    command -v mokutil >/dev/null || die 'Install mokutil to check Secure Boot first.'
    state=$(mokutil --sb-state 2>&1) || die "$state"
    if [[ $state != *'SecureBoot disabled'* && -z $(modinfo -F signer ./r8152.ko) ]]; then
        die "$state. The test module is unsigned. No driver change made."
    fi
fi
shopt -s nullglob
adapters=()
for dev in /sys/class/net/*; do
    [[ -L $dev/device/driver ]] || continue
    [[ $(basename "$(readlink -f "$dev/device/driver")") == r8152 ]] && adapters+=("$dev")
done
[[ ${#adapters[@]} == 1 ]] || die 'Connect just the dock and disconnect other r8152 adapters.'
usb=$(realpath "${adapters[0]}/device/..")
[[ $(<"$usb/idVendor") == 0bda && $(<"$usb/idProduct") == 8156 ]] || die 'Expected a Realtek 0bda:8156.'
[[ -d /sys/module/r8152 ]] || die 'Stock module not loaded.'
holders=(/sys/module/r8152/holders/*)
[[ ${#holders[@]} == 0 ]] || die "Driver in use by ${holders[*]}. No driver change made."
echo "This will interrupt Ethernet on ${adapters[0]##*/} and run discovery only."
read -r -p 'Type scan to continue from a local terminal: ' answer
[[ $answer == scan ]] || exit 1
sudo -v
temporary=0
restore_driver() {
    local rc=$?
    trap - EXIT INT TERM HUP
    echo 'Restoring installed r8152 driver...'
    if (( temporary )); then
        sudo rmmod r8152 || { echo 'Could not unload temporary module. Reboot to restore the installed driver.' >&2; exit 1; }
    fi
    sudo modprobe r8152 || { echo 'Run sudo modprobe r8152 or reboot to restore Ethernet.' >&2; exit 1; }
    echo 'Installed driver loaded. Give Ethernet a few seconds to reconnect.'
    exit "$rc"
}
trap restore_driver EXIT
trap 'exit 130' INT TERM HUP
sudo rmmod r8152
sudo insmod ./r8152.ko
temporary=1
for attempt in {1..15}; do
    for net in "$usb"/*:*/net/*; do
        info=$(ethtool -i "${net##*/}" 2>/dev/null) || continue
        if grep -q '^version: v2\.21\.4' <<< "$info"; then
            echo "$info"
            sudo "$pg" /s
            exit 0
        fi
    done
    sleep 1
done
die 'The test driver did not bind to the dock within 15 seconds.'
