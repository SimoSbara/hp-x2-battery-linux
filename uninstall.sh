#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Usage: sudo ./uninstall.sh [kernel-release], then reboot
set -eu
PATH=/sbin:/usr/sbin:/bin:/usr/bin
[ "$(id -u)" = 0 ] || { echo "error: run as root" >&2; exit 1; }
rel=${1:-$(uname -r)}
dest=/lib/modules/$rel/updates/axp288
rm -f "$dest"/{axp20x,axp20x-i2c,axp288_adc,extcon-axp288,axp288_fuel_gauge,axp288_charger}.ko
rmdir "$dest" 2>/dev/null || true
depmod "$rel"
echo "removed, reboot to finish"
