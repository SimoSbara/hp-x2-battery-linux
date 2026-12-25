#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Install the modules from build/modules. Usage: sudo ./install.sh
set -euo pipefail
PATH=/sbin:/usr/sbin:/bin:/usr/bin
here=$(cd "$(dirname "$0")" && pwd)
die() { echo "error: $*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "run as root"
# The charger driver only raises the input limit to 3 A on the boards it knows
[ "$(cat /sys/class/dmi/id/board_name)" = 813E ] || die "only for the HP Pavilion x2 with board 813E"
mods=$here/build/modules
[ -f "$mods/axp20x.ko" ] || die "run build.sh first"
rel=$(modinfo -F vermagic "$mods/axp20x.ko" | cut -d' ' -f1)
[ -d "/lib/modules/$rel/kernel" ] || die "kernel $rel is not installed"
dest=/lib/modules/$rel/updates/axp288
mkdir -p "$dest"
install -o root -g root -m 644 "$mods"/*.ko "$dest/"
depmod "$rel"
echo "installed for $rel, they load by themselves at the next boot"
