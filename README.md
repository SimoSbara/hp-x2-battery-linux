# Battery and charging on Linux for the HP Pavilion x2 Detachable (813E)

On the HP Pavilion x2 Detachable (board **813E**, Atom x5-Z8300, Cherry Trail)
with a kernel built without the AXP288 drivers, such as the Slackware one:

- there is no battery indicator;
- the battery **may discharge even with the charger connected** and the orange
  LED on.

The drivers are already in the Linux kernel, they are only not enabled. The
scripts here build them, unmodified, as extra modules for the kernel you have.

## Why it does not charge

The power chip (X-Powers AXP288) does not recognise the Type-C charger and stays
at its 500 mA input limit, less than what the laptop uses. The mainline
`axp288_charger` driver has a special case for this board and raises the limit
to 3 A, like HP's firmware does. Measured on my machine with the HP charger:

| | Without the driver | With the driver |
|---|---|---|
| Input limit (register 0x35) | 500 mA | 3000 mA |
| Battery status | Discharging | Charging |
| Battery current | -0.3 to -1.1 A | about +2 A |

The first column was measured with only the fuel gauge driver loaded. That one is
enough for the indicator, but not for charging.

## Do you need this?

    cat /sys/class/dmi/id/board_name          # must print 813E
    ls /sys/class/power_supply                # empty, or no axp288_charger

If you build your own kernel, just enable these options instead:
`CONFIG_MFD_AXP20X_I2C`, `CONFIG_AXP288_ADC`, `CONFIG_EXTCON_AXP288`,
`CONFIG_AXP288_FUEL_GAUGE` and `CONFIG_AXP288_CHARGER`.

## Build and install

You need the kernel build tools and the **full source** of the kernel you run,
configured with its config and prepared:

    cp /boot/config-$(uname -r) /path/to/linux/.config    # name varies
    make -C /path/to/linux olddefconfig modules_prepare

Then:

    ./build.sh /path/to/linux
    sudo ./install.sh
    sudo reboot

Check the result, with the charger connected:

    grep . /sys/class/power_supply/axp288_*/{status,capacity,current_now,input_current_limit} 2>/dev/null

`sudo ./uninstall.sh` removes everything. The modules must be built again for
every kernel update. Secure Boot needs signed modules.

## Please note

- **Use the HP charger or another one which can give 3 A.** On this board the
  driver sets 3 A with any source, so avoid weak chargers and the USB ports of
  other computers.
- The fuel gauge is read at most once a minute, so the numbers do not change at
  every reading.
- Charge voltage and current stay as set by the firmware.
- Tested on one machine, with Slackware 15.0 and its 7.3.11 generic kernel.
  There is no warranty: this is about a battery, check it the first times.

## See also

- [ov9728-linux](https://github.com/SimoSbara/ov9728-linux): webcam
- [slackware-hp-x2-sdcard](https://github.com/SimoSbara/slackware-hp-x2-sdcard):
  microSD reader

## Credits and licence

All the work is in the kernel drivers, by their authors. The special case for
this laptop is explained in detail in the comments of
`drivers/power/supply/axp288_charger.c`. The scripts are GPL-2.0, see `COPYING`.
