#!/bin/bash
# SPDX-License-Identifier: GPL-2.0
# Build the AXP288 battery and charger modules from the source of the kernel
# they are for. Neither the source tree nor the drivers are modified.
# Usage: ./build.sh /path/to/linux-source
set -euo pipefail
PATH=$PATH:/sbin:/usr/sbin
here=$(cd "$(dirname "$0")" && pwd)
die() { echo "error: $*" >&2; exit 1; }
[ $# = 1 ] || { echo "usage: $0 /path/to/linux-source" >&2; exit 1; }
src=$(cd "$1" && pwd)
files="drivers/mfd/axp20x.c drivers/mfd/axp20x-i2c.c
  drivers/iio/adc/axp288_adc.c drivers/extcon/extcon-axp288.c
  drivers/power/supply/axp288_fuel_gauge.c drivers/power/supply/axp288_charger.c"
[ -f "$src/include/generated/autoconf.h" ] || die "configure the source and run 'make modules_prepare' first"
for f in $files; do [ -f "$src/$f" ] || die "$src/$f not found, a full kernel source is needed"; done
grep -q 'DMI_BOARD_NAME, "813E"' "$src/drivers/power/supply/axp288_charger.c" ||
  die "the charger driver of this kernel does not know board 813E"

work=$here/build
rm -rf -- "$work"
mkdir -p "$work/src" "$work/modules"
for f in $files; do cp "$src/$f" "$work/src/"; done
echo 'obj-m := axp20x.o axp20x-i2c.o axp288_adc.o extcon-axp288.o axp288_fuel_gauge.o axp288_charger.o' > "$work/src/Makefile"
args=(-C "$src" -j"$(nproc)" M="$work/src")
# Without a full kernel build there is no symbol list: depmod finds the
# dependencies at install time instead
[ -f "$src/Module.symvers" ] || args+=(KBUILD_MODPOST_WARN=1)
make "${args[@]}" modules
cp "$work"/src/*.ko "$work/modules/"
[ "$(ls "$work/modules" | wc -l)" = 6 ] || die "expected 6 modules"
echo "modules for $(modinfo -F vermagic "$work/modules/axp20x.ko") are in build/modules"
