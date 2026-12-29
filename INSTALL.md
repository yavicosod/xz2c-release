# Installing

For the **Sony Xperia XZ2 Compact (H8314, H8324) only**.

> **Everything on the phone is erased** the first time you install. Photos, messages, apps and the internal storage are gone afterwards. Copy what you need to a computer first.

> **Not tested from start to finish:** steps 3 and 4 follow LineageOS's official instructions for this phone. The ROM itself was installed many times, but always on a phone that already had an earlier build of it.

## You need

- A phone with an **unlocked bootloader**. Sony explains how on its [unlock page](https://opendevices.sony.net/aosp-on-xperia-open-devices/get-started/unlock-bootloader/). Dial `*#*#7378423#*#*`, then open Service info > Configuration: it must say `Bootloader unlock allowed: Yes`. Unlocking erases the phone. **Sony's method also deletes your DRM keys.** To keep them, use [xperable](https://github.com/j4nn/xperable) instead. Read its instructions first: it needs certain firmware versions. Back up your keys before you continue.
- The last Sony firmware, **Android 10**, installed at least once before. If you already run LineageOS 17.1 or newer, you have it.
- A computer with `adb` and `fastboot` ([platform-tools](https://developer.android.com/tools/releases/platform-tools)) and a USB cable.
- A charged battery, 50 % or more.

From the [download page](https://github.com/yavicosod/xz2c-release/releases/latest):

| File | Purpose |
|---|---|
| `lineage-24.0-*-UNOFFICIAL-apollo.zip` | the ROM |
| `boot.img` | kernel and recovery |
| `dtbo.img` | hardware description for the kernel |
| `vbmeta.img` | turns off the check for Sony's signature |
| `SHA256SUMS` | to check the downloads |

Always use the four files of the same build together.

## 1. Check the files

Linux: `sha256sum -c SHA256SUMS`

Windows PowerShell, compare the result with the line in `SHA256SUMS`:

```powershell
Get-FileHash *.zip, *.img
```

## 2. Start fastboot mode

1. Turn the phone off and unplug the cable.
2. Hold **Volume Up** and plug the cable in.
3. The light turns blue. Then check the connection:

```
fastboot devices
```

One line with a serial number must appear.

## 3. Flash the recovery

```
fastboot flash dtbo dtbo.img
fastboot flash vbmeta vbmeta.img
fastboot flash boot boot.img
```

Each command must end with `OKAY` or `Finished`. A line such as `Fetching super ... FAILED` before that is harmless.

Unplug the cable. Hold **Volume Down + Power** until the recovery starts.

If the phone still has LineageOS 22.2 or older, do this step anyway. The older recovery refuses these files because it knows the phone as `xz2c`.

## 4. Copy the firmware to the second slot

Once per phone. Skip it if you did it for an earlier LineageOS version.

The phone has two copies of its system, called slots. The unused one can hold old firmware, which can leave the phone unable to start.

1. Download `copy-partitions-20261011-signed.zip` from the [LineageOS tools page](https://mirrorbits.lineageos.org/tools/copy-partitions-20261011-signed.zip).
2. On the phone: **Apply update > Apply from ADB**. On the computer:

```
adb -d sideload copy-partitions-20261011-signed.zip
```

3. On the phone: **Advanced > Reboot to recovery**.

## 5. Erase the data

On the phone: **Factory reset > Format data / factory reset**, and confirm.

Do not skip this. With old data the phone returns to the recovery and says that the data may be corrupt.

## 6. Install the ROM

1. On the phone: **Apply update > Apply from ADB**.
2. On the computer, with the real file name:

```
adb -d sideload rom.zip
```

The computer often stops at 47 % and prints `adb: failed to read command: Success` or `Total xfer: 1.00x`. That is normal. What counts is the phone: it must say `Install completed with status 0`.

If the recovery asks whether to continue because the signature check failed, answer **Yes**. If it warns about a downgrade, the build date of the new file is older than the installed one: continue only if you want that.

## 7. Add-ons (optional)

Google apps are not included. If you want them, install a package for **Android 17, arm64** now, before the first start:

1. Answer **Yes** when the recovery asks to restart for add-ons, or choose **Advanced > Reboot to recovery**. This is needed: the ROM went to the other slot.
2. **Apply update > Apply from ADB**, then `adb -d sideload gapps.zip`.

No add-on package was tested with these builds.

## 8. Start

**Reboot system now.** The first start takes a few minutes.

## Updating

To a newer build of this ROM. No data is lost.

1. Settings > System > Developer options: turn on USB debugging. Then:

```
adb -d reboot sideload
adb -d sideload new-rom.zip
```

2. Install your add-ons again if you use any, as in step 7.
3. Reboot.

The previous build stays on the other slot. If the new one does not start after several tries, the phone goes back to it by itself. To force that, in fastboot mode:

```
fastboot getvar current-slot
fastboot set_active other
```

This also works with builds other people made from this project, if they kept the public keys ([BUILDING.md](BUILDING.md), step 5) and the security patch date is not older. A build signed with other keys needs step 5 of this page again, which erases the phone. Only install builds from people you trust.

## Back to Sony's software

Sony's [Xperia Companion](https://support.sony.com/) (Software repair) or Newflasher with an XZ2 Compact firmware. This erases the phone.

## Problems

| What you see | What to do |
|---|---|
| `kInstallDeviceOpenError` | You used an older recovery. Do step 3 with this build's `boot.img` |
| "Can't load Android system. Your data may be corrupt" | Do step 5 |
| `This package is for device: apollo; this device is xz2c` | Do step 3 |
| Sony logo for more than 10 minutes | Hold Volume Down + Power for the recovery, and report it |
| No mobile data after adding a second SIM | Settings > Network & internet > SIMs: choose the SIM for data |
| WiFi calling does not connect | Turn airplane mode on and off once, wait a minute |

A useful report has the ROM file name, the phone model, what you did, and a log taken right after the problem:

```
adb logcat -b all -d > log.txt
```

A log can contain phone numbers, Wi-Fi names and location data. Look through it before you post it.
