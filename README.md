# LineageOS 24.0 (Android 17) for the Sony Xperia XZ2 Compact

An unofficial build for the Xperia XZ2 Compact (H8314, H8324), and everything needed to build it yourself from the official LineageOS source.

> **This port was developed with Claude Code.** Claude wrote most of the code changes made for this port, the commit messages and these guides, directed by a person who tested the result on a real phone. Changes taken from other developers carry their names. Nobody else has reviewed the code. Keep that in mind when you decide whether to use it.

| I want to | Read |
|---|---|
| install the ROM | [INSTALL.md](INSTALL.md) |
| build the ROM | [BUILDING.md](BUILDING.md) |
| understand the problems and how they were fixed | [HOW-IT-WORKS.md](HOW-IT-WORKS.md) |
| see every change, and by whom | [CHANGES.md](CHANGES.md) |

This build is not made, checked or supported by LineageOS, Anthropic or Sony. Do not ask them for help. You install it at your own risk: unlocking and flashing erases the phone and can make it unusable.

The official LineageOS version for this phone is [22.2](https://wiki.lineageos.org/devices/xz2c/). If you need a phone you can rely on, use that one.

## Flashing, short version

For the XZ2 Compact (H8314, H8324) only.

> **The first install erases everything on the phone.** Copy what you need to a computer first.

> **Unlocking the bootloader with [Sony's official method](https://opendevices.sony.net/aosp-on-xperia-open-devices/get-started/unlock-bootloader/) deletes your DRM keys.** To keep them, use [xperable](https://github.com/j4nn/xperable). Read its instructions first: it needs certain firmware versions. Back up your keys before you continue.

You need a computer with `adb` and `fastboot` ([platform-tools](https://developer.android.com/tools/releases/platform-tools)), a USB cable, and a phone with an unlocked bootloader that has had Sony's Android 10 firmware. Download the files from the [release page](https://github.com/yavicosod/xz2c-release/releases/latest).

1. **Start fastboot mode.** Turn the phone off. Hold **Volume Up** and plug in the cable. The light turns blue.
2. **Flash the recovery and kernel:**

   ```
   fastboot flash dtbo dtbo.img
   fastboot flash vbmeta vbmeta.img
   fastboot flash boot boot.img
   ```
3. **Start the recovery.** Unplug the cable, then hold **Volume Down + Power**.
4. **Copy the firmware to the second slot.** Once per phone: skip it if you did it for an earlier LineageOS version. Without it, the phone may not start. Download [copy-partitions-20261011-signed.zip](https://mirrorbits.lineageos.org/tools/copy-partitions-20261011-signed.zip). On the phone, choose **Apply update > Apply from ADB**, then:

   ```
   adb -d sideload copy-partitions-20261011-signed.zip
   ```
   Then choose **Advanced > Reboot to recovery**.
5. **Erase the data.** Choose **Factory reset > Format data / factory reset**.
6. **Install the ROM.** Choose **Apply update > Apply from ADB**, then:

   ```
   adb -d sideload lineage-24.0-20261229-UNOFFICIAL-apollo.zip
   ```
   The computer may stop at 47 %. That is normal: the phone must say `Install completed with status 0`.
7. Choose **Reboot system now**. The first start takes a few minutes.

**To update later,** without losing data: turn on USB debugging, run `adb -d reboot sideload`, then `adb -d sideload` with the new file.

Details, checksums and help with errors: [full installation guide](INSTALL.md).

## The name "apollo"

Sony calls this phone Apollo, and so do these source trees. LineageOS calls it `xz2c`. Other brands also have a phone named "apollo": never install a file for one of those, and never install this file on another phone.

## What works

Tested by one person on one H8324 (dual SIM):

- Calls, SMS, mobile data, two SIM cards
- WiFi calling, also in airplane mode, with one operator
- Wi-Fi, hotspot, Bluetooth, GPS, NFC
- Both cameras, video recording, flash and flashlight
- Fingerprint reader
- Encryption, SELinux enforcing

## What does not work, or is not certain

| Topic | State |
|---|---|
| H8314 (single SIM) and Docomo models | Not tested |
| First installation on a phone that never had this port | Written from LineageOS's official steps, not tested from start to finish |
| Google apps and other add-ons | Not tested |
| VoLTE and WiFi calling | Depend on the operator. The phone needs a matching modem profile, see `modem-config` in the shared device tree |
| WiFi calling after leaving Wi-Fi range abruptly | Can take a few minutes to come back |
| Protected video in HD (Netflix and similar), wireless display | Not tested |
| Battery life over several days | Not measured |

## Security notes

Read these before you use the ROM every day.

- **Public keys, on purpose.** The build is signed with Android's public test keys, so that anyone can change the ROM and install the result without erasing the phone. The price: anyone can also sign an app or an update that this ROM trusts like a part of itself. Install only apps and updates from sources you trust, and compare the checksum. If that is not acceptable for you, build the ROM with your own key.
- **Network rules may fail open.** Android 17 expects a newer kernel than this phone's 4.9. When one of its network filter programs cannot load, this port continues without it instead of refusing to start. Data Saver, per-app network limits and the firewall may then not block what they show as blocked.
- **One helper runs with root rights.** `vowifi-fix.sh` repairs the WiFi calling connection and runs in the `su` domain. The system starts it, and it takes no input.
- **Policy checks are relaxed at build time** (`SELINUX_IGNORE_NEVERALLOWS`), because the older Qualcomm policy breaks some of Android 17's rules. SELinux itself is enforcing.
- **Vendor files date from 2018 to 2020.** Sony no longer updates them. The Android security patch date shown in Settings does not cover them.
- **The bootloader stays unlocked.** Do not lock it again with this ROM installed: the phone will not start.

## Source code

| Part | Based on |
|---|---|
| Platform | official LineageOS 24.0, plus the patches in [patches](patches) |
| Device tree | [kanonify01/android_device_sony_apollo](https://github.com/kanonify01/android_device_sony_apollo) |
| Shared device tree | [aoitsme/android_device_sony_tama-common](https://github.com/aoitsme/android_device_sony_tama-common) |
| Kernel (GPL-2.0) | [kanonify01/android_kernel_sony_sdm845](https://github.com/kanonify01/android_kernel_sony_sdm845) |
| Vendor files | [kanonify01/proprietary_vendor_sony_apollo](https://github.com/kanonify01/proprietary_vendor_sony_apollo), [aoitsme/proprietary_vendor_sony_tama-common](https://github.com/aoitsme/proprietary_vendor_sony_tama-common) |

If you pass on a build, publish the exact kernel source with it. The GPL requires that.

## Credits

- LineageOS, and Danny Trunk (dtrunk90), its maintainer of this phone
- aoitsme, kanonify01, Sorayukii and romiyusnandar, who brought the device trees to newer Android versions
- Pierre-Hugues Husson, Michael Bestas, Doze-off, Ido Ben-Hur, koron393, Aryan Sinha, Alberto Ponces, ChonDoit, Yumi Yukimura and angelomds42, whose patches make Android 17 run on kernel 4.9
- techyminati, for the [fuck-bpf](https://github.com/techyminati/fuck-bpf) collection
- TheMuppets, for the original vendor files

Some changes were already in the source trees and their author is not known. They are marked in [CHANGES.md](CHANGES.md). If one is yours, please say so.
