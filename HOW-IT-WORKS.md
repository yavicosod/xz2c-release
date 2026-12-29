# How this port works

What stood between Android 17 and a phone from 2018, what was done about it, and where to find each fix. Useful if you want to change this ROM, or port Android 17 to another phone with an old kernel.

[CHANGES.md](CHANGES.md) is the complete list with the author of every change. This page explains the important ones. Fixes marked with a name come from that developer.

- [The basic problem](#the-basic-problem)
- [Part 1: Making it start](#part-1-making-it-start)
- [Part 2: Networking on kernel 4.9](#part-2-networking-on-kernel-49)
- [Part 3: Hardware](#part-3-hardware)
- [Part 4: WiFi calling](#part-4-wifi-calling)
- [Part 5: Speed](#part-5-speed)
- [Part 6: Recovery](#part-6-recovery)
- [How to find problems like these](#how-to-find-problems-like-these)

## The basic problem

The phone has three layers of very different age:

| Layer | Age |
|---|---|
| Platform | Android 17, LineageOS 24.0 |
| Kernel | Linux 4.9.337 |
| Vendor files (camera, graphics, modem) | 2018 to 2020, closed source |

The vendor files cannot be rebuilt, and Android 17 removes interfaces they need. So most fixes here do one of three things:

1. put back an interface that Android removed
2. let Android go on when the old kernel lacks a feature
3. correct a bug that only shows with these old drivers

## Part 1: Making it start

These four stopped the phone one after the other. Each only became visible when the one before it was fixed.

### 1. The installation fails with `kInstallDeviceOpenError`

- **Cause:** Android 17 needs dynamic partitions, which share one "super" area. This phone was sold with fixed partitions, so there is no description of that area to start from.
- **Fix:** recovery creates the description itself, from a list of partitions that the kernel command line passes on. It describes only the slot being installed to, so the other slot still starts.
- **Where:** `system/update_engine`, and `BOARD_KERNEL_CMDLINE` in `device/sony/tama-common`

### 2. The phone returns to recovery with `enablefilecrypto_failed`

- **Cause:** `vold`, which sets up encryption, looks up the `/metadata` partition. This phone has none, and `vold` crashed on the empty answer.
- **Fix:** check for the empty answer. Kernel 4.9 also uses an older way to hand over encryption keys, which two patches by Michael Bestas bring back.
- **Where:** `system/vold`, `system/core`

### 3. The phone stays on the Sony logo: no memory for the HALs

- **Cause:** old kernels share memory between hardware parts through ION (`/dev/ion`). Android 17 removed all SELinux rules for it, so the graphics, camera, DRM and key storage services were refused.
- **Fix:** put the rules back.
- **Where:** `system/sepolicy`

### 4. The phone stays on the Sony logo: `gralloc-mapper is missing`

- **Cause:** the graphics memory driver is older than what Android 17 accepts by default.
- **Fix:** LineageOS has a switch for old drivers. One line turns it on:

  ```make
  $(call soong_config_set_bool,libui,legacy_gralloc,true)
  ```

- **Where:** `common.mk` in `device/sony/tama-common`

## Part 2: Networking on kernel 4.9

Android 17 counts and filters network traffic with small programs that it loads into the kernel (eBPF). Kernel 4.9 cannot load all of them. An unchanged Android 17 treats that as fatal and restarts.

- **The kernel version is overridden** for eBPF only (`ro.bpf.kver_override`), because the network services refuse to start on 4.9.
- **Load errors are no longer fatal.** Patches by Pierre-Hugues Husson, Doze-off, Aryan Sinha, Alberto Ponces, ChonDoit and others turn aborts into warnings. Most come from the TrebleDroid project and the [fuck-bpf](https://github.com/techyminati/fuck-bpf) collection.
- **Data usage per app** was empty as a side effect of the override: Android believed that the kernel could read counters in batches. The fix asks the kernel instead of trusting the version number.

**The price:** when a filter program is missing, traffic is allowed, not blocked. See the security notes in the [README](README.md#security-notes).

- **Where:** `packages/modules/Connectivity`, `packages/modules/DnsResolver`, `system/bpf`, `system/netd`, `product.prop` in `device/sony/tama-common`
- **Check:** `adb shell dumpsys netstats detail` must show numbers under the UID stats

## Part 3: Hardware

### Photos are completely green

- **Cause:** two threads ask the graphics driver for the display at the same moment. This old driver then gives each of them a different one. When one is closed, graphics memory closes for both.
- **Fix:** hold the existing lock during the call to the driver as well, so that the second thread has to wait.
- **Where:** `frameworks/native`, `opengl/libs/EGL/egl_display.cpp`

### The picture freezes when switching between front and back camera

- **Cause:** a bug in Android itself. `Camera2Client` remembers the preview window in a variable without a starting value. The new camera can get the memory of the old one, find the old window in it, and decide that there is nothing to do.
- **Fix:** start both variables at 0. In a test, 15 of 16 switches froze before the fix and 0 of 14 after it.
- **Affects:** apps that use Android's original camera interface
- **Where:** `frameworks/av`

### Crashes in the camera and neural network files

- **Cause:** these closed files create an Android object (`GraphicBuffer`) themselves and reserve the size it had years ago. It is larger now.
- **Fix:** a small library (`libshim_graphicbuffer`) reserves the correct size. `extract-files.py` redirects the closed files to it.
- **Where:** `shims/` in `device/sony/tama-common`, `extract-files.py` in both device trees

### The flash and the flashlight stay dark

- **Cause:** a general Qualcomm SELinux rule labels every LED controller as "graphics", so the camera was not allowed to use the flash.
- **Fix:** a more precise rule for this one controller.
- **Where:** `sepolicy/vendor/file_contexts` in `device/sony/tama-common`

### NFC

- **Cause:** the source tree used the service for a Sony chip, through an interface that does not work on Android 17. This phone has an NXP PN553.
- **Fix:** use the NXP service, with matching kernel entry, settings and firmware.
- **Where:** `device/sony/*`, `kernel/sony/sdm845`, `vendor/sony/tama-common`

### The notification light

- **Cause:** Android 17 removed the interface `android.hardware.light@2.0` that Sony's file is written for.
- **Fix:** put the interface back.
- **Where:** `hardware/interfaces`

## Part 4: WiFi calling

In most newer phones Android builds the secure tunnel to the operator. In this phone the modem does it alone and does not tell Android everything. That caused five separate problems:

| Problem | Cause | Fix |
|---|---|---|
| Never registers with some operators | The modem loads a profile without WiFi calling | Add a profile for that operator's configuration in `modem-config` |
| Stops after Wi-Fi reconnects | The closed service `netmgrd` does not restore its network rules | `vowifi-fix.sh` restores them |
| Refuses to register again after airplane mode | Wi-Fi goes off before the modem has closed its tunnel | Wait 1.5 seconds before Wi-Fi goes off |
| Calls in airplane mode end at once with "Radio off" | Android sees no mobile service and refuses the call | Count active WiFi calling as service |
| The operator name stays empty | Same missing information | Ask the calling service instead |

- **Where:** `modem-config`, `vowifi-fix.sh` and `rro_overlays/WifiOverlay` in `device/sony/tama-common`, plus `frameworks/opt/telephony` and `frameworks/base`

`vowifi-fix.sh` also loads the right modem profile for the second SIM. It runs in the `su` domain, which only exists in `userdebug` and `eng` builds. A `user` build needs its own SELinux domain for it.

**For your operator:** the modem picks its settings by a configuration name, and `modem-config` has one folder for each name. If your operator offers WiFi calling and it never registers, a missing folder is one possible reason. VoLTE and WiFi calling also need the operator to accept this phone model, which no ROM can change.

## Part 5: Speed

| Change | Effect | Where |
|---|---|---|
| Keep memory fast during a fingerprint scan | A scan takes about 140 ms instead of 400 ms. Sony's file asks for this, but LineageOS only has an empty function there. | `hardware/qcom-caf/common` |
| Raise the lowest GPU clock to 520 MHz during blur | The clock went up too late, and frames were lost | `configs/powerhint.json` |
| Calculate the Settings page animation in the color space of the content | 49 color conversions per pixel become one. Before, 5 of 30 frames were lost. | `frameworks/native` |
| lz4 instead of zstd for compressed memory | Apps come back faster, at the price of less compression | `init.qcom.rc` |
| Compile everyday apps during the build | They are fast from the first start, not only after a night on the charger | `common.mk` |
| Build the kernel for speed, not size | `-O2` instead of `-Os` | `tama_apollo_defconfig` |
| Use the normal CPU clock thresholds | The old value pushed every core to a high clock under any load | `init.qcom.power.rc` |

Files without a repository name are in `device/sony/tama-common`. The defconfig is in `kernel/sony/sdm845`.

## Part 6: Recovery

Touch did not work in recovery, for two reasons:

1. The touch driver waits for a start signal, which only the normal system sent. Recovery now sends it too.
2. The driver never reported that a finger was lifted, so taps did nothing. It now reports `BTN_TOUCH`, as in LineageOS 22.2.

- **Where:** `init.recovery.qcom.rc` in `device/sony/tama-common`, `clearpad_core.c` in the kernel

## How to find problems like these

**Look for what Android removed.** If something worked in the last version, search the history of the platform for a commit that starts with "Remove". Then check whether LineageOS has a switch that brings it back. This solved most of Part 1.

**Compare with a version that works.** The official LineageOS 22.2 works on this phone. Compare its vendor files with yours by checksum: a missing or different file is a strong hint.

**Read the logs.**

```bash
adb logcat -b all > log.txt          # everything since the start
adb shell dmesg > kernel.txt         # kernel, needs "adb root" first
adb logcat -b all | grep "avc: *denied"   # refused by SELinux
```

**When the phone does not start at all,** the logs are lost at the restart, because this phone does not keep them. What worked: add a temporary service to an init file that writes `logcat` and `dmesg` to files in `/data`, let the start fail, and read the files from recovery. Remove the service before you share a build.

**Change one thing at a time,** and start from a full restart when you test. A fix that is tried on a running phone can behave differently after a clean start.

**Logs are private.** They can hold phone numbers, Wi-Fi names and your location. Read them before you post them.
