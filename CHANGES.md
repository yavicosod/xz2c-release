# Changes

Every change of this port on top of its sources, oldest first. This list is generated from the commits. For the story behind the important ones, read [HOW-IT-WORKS.md](HOW-IT-WORKS.md).

**By** is the author of the change. `this port` marks work done for this port. *unknown* marks a change that was already in the source tree when the commits were made and whose author could not be found. If one is yours, please say so and it will be corrected.

## Device repositories

### `device/sony/apollo`

Based on commit `7395de4e041e`.

| Change | Why | By |
|---|---|---|
| apollo: Use the tama_apollo defconfig |  | *unknown* |
| apollo: Add the NXP NFC configuration |  | this port |
| apollo: Allocate GraphicBuffer through libui for the camera blob | libsomc_chokoballpal allocates the object with the size it had when it was built. Redirect the allocation to the tama-common shim. | this port |
| apollo: Set the position of the power button | The lock and unlock animations started about 25 mm above the button. | this port |

### `device/sony/tama-common`

Based on commit `4913c8c3ba9e`.

| Change | Why | By |
|---|---|---|
| tama-common: sepolicy: Use the vendor_ prefixed QCOM types | The legacy QCOM policy now prefixes its types with vendor_. Rename our uses and drop the two properties it already declares. | *unknown* |
| tama-common: sepolicy: Let radio reach the data factory through cnd | QtiTelephonyService and the CNE app talk to the data factory HAL that cnd serves. | this port |
| tama-common: sepolicy: Allow modemswitcher to read the multi-SIM config |  | this port |
| tama-common: sepolicy: Allow rild to read the Trim Area through tad |  | this port |
| tama-common: sepolicy: Allow sensors to read their calibration | Rename the sensors type to vendor_sensors in the same file. | this port |
| tama-common: sepolicy: Label the RGBC-IR sensor notify nodes | The camera HAL uses them. The input number depends on the probe order. | this port |
| tama-common: sepolicy: Label the flash LED controller | The generic QCOM rule labels every PMIC LED controller as graphics, so the camera HAL could not turn on the torch or the photo flash. | this port |
| tama-common: sepolicy: Add rules for the Bluetooth HAL and msm_ipc |  | this port |
| tama-common: Ignore neverallow rules | The legacy policy violates some of them. This has to go before the tree can be submitted. | *unknown* |
| tama-common: Set the kernel cross compile prefix |  | *unknown* |
| tama-common: Pass the super block devices on the cmdline | Recovery needs the list to create the retrofit super layout on a phone that still has static partitions. | this port |
| tama-common: Override the kernel version for eBPF | Android 17 does not start its network services on kernel 4.9. | *unknown* |
| tama-common: Update the VINTF manifests | Raise the target level to 7 and list the HIDL Bluetooth audio and health HALs in the framework matrix. | *unknown* |
| tama-common: Drop the WFD HDCP DRM instances | No HAL on the phone serves them. | this port |
| tama-common: Switch NFC to the NXP AIDL service | The CXD22xx service is HIDL only and does not work on Android 17. This phone carries an NXP PN553. | this port |
| tama-common: Allocate GraphicBuffer through libui for the NN HAL | The blobs allocate the object themselves, with the size it had when they were built. Redirect the allocation to a shim that knows the real size. | this port |
| tama-common: Drop the camera EGL shim | It worked around a race on the EGL display, which is now fixed in frameworks/native. | this port |
| tama-common: Enable legacy gralloc in libui | The gralloc blobs are older than what libui supports by default. | this port |
| tama-common: Work around netmgrd dropping the VoWiFi rules | netmgrd does not restore its modem proxy rules after Wi-Fi reconnects, so the modem cannot reach the ePDG. The service still runs as su and needs its own domain before it can be submitted. | this port |
| tama-common: overlay: Delay the Wi-Fi disconnect when IMS is lost | The modem closes its ePDG tunnel after the IMS network is lost. If Wi-Fi goes down first, the ePDG rejects the next VoWiFi registration. | this port |
| tama-common: Keep the SIM powered in airplane mode | VoWiFi needs the SIM to authenticate. | *unknown* |
| tama-common: modem-config: Add S8683.1 | Select the VoLTE and VoWiFi modem profile. | this port |
| tama-common: power: Raise the minimum GPU clock for expensive rendering | The clock governor reacts too late for blur, which drops frames. | this port |
| tama-common: power: Keep the default schedutil hispeed values | A hispeed_load of 0 pushes every core to its hispeed frequency. | this port |
| tama-common: Use lz4 for zram | It decompresses faster than zstd, which matters more than its lower compression ratio when apps resume. | this port |
| tama-common: Do not disable SurfaceFlinger backpressure |  | this port |
| tama-common: Compile the everyday apps at build time | They otherwise run uncompiled until the first idle night on a charger. | this port |
| tama-common: Start the touch driver in recovery | The driver waits for a write to post_probe_start, which only init.qcom.rc did. Label the node so that init may write it. | this port |

### `kernel/sony/sdm845`

Based on commit `577ceafb6e61`.

| Change | Why | By |
|---|---|---|
| Makefile: Do not fail on implicit enum casts | Clang 22 turns them into errors. | *unknown* |
| qcacld: ce: Return a QDF status from hif_send_head | Part of the change below, for this file only. | angelomds42 ([source](https://github.com/LineageOS/android_kernel_qcom_sm8150/commit/d533091d4c93)) |
| ARM64: dts: tama: Bind the PN553 NFC driver |  | this port |
| arm64: configs: apollo: Disable the compat vDSO |  | *unknown* |
| arm64: configs: apollo: Optimize for performance | Build with -O2 instead of -Os and turn off Polly. | this port |
| input: clearpad: Report BTN_TOUCH | Recovery needs it to see that a finger was lifted. Without it, taps do nothing. LineageOS 22.2 reports it as well. | this port |
| misc: tcs3490: Do not disable vdd twice on camera close | The color sensor shares a supply with the cameras and was switched off a second time, which logged a kernel warning. | this port |
| leds: qpnp-wled: Keep the minimum level after scaling | At the lowest brightness the level was rounded down to 0. The backlight went off instead of dim, and the chip reported about 140 faults per second. | this port |
| input: clearpad: Do not suspend twice on screen off | The touch controller was put to sleep twice each time the screen went off. | this port |
| regulator: qpnp-labibb: Enable the IBB interrupt after LAB is set up | The interrupt of the display supply fired before its driver was ready, which logged a kernel warning at every start. | this port |

### `vendor/sony/apollo`

Based on commit `c1e772ada7d3`.

| Change | Why | By |
|---|---|---|
| apollo: Allocate GraphicBuffer through the shim in the camera blob | Generated by extract-files.py. | this port |

### `vendor/sony/tama-common`

Based on commit `74d1fbd0f597`.

| Change | Why | By |
|---|---|---|
| tama-common: Restore the original camera blobs | The patched ones worked around a race that is now fixed in frameworks/native. These are the files of LineageOS 22.2. | this port |
| tama-common: Switch NFC to NXP | Drop the CXD22xx HAL and add the PN553 firmware of LineageOS 22.2. | this port |
| tama-common: Allocate GraphicBuffer through the shim in the NN HAL | Generated by extract-files.py. | this port |
| tama-common: Drop the light 2.0 dependency of the Sony interface | Android 17 removed android.hardware.light@2.0 as a system library. | *unknown* |

## Platform

### `build/soong`

Based on commit `e25cd8c9937e`.

| Change | Why | By |
|---|---|---|
| soong_api: Write the data through a file | Holding the JSON and the zip in memory takes too much of it on a computer with 16 GB. | *unknown* |
| Limit the memory of soong_build | Set a default GOMEMLIMIT of 20 GiB, so that the build fits in 16 GB of memory plus swap. SOONG_GOMEMLIMIT overrides it. A similar open change: https://review.lineageos.org/c/520318 | *unknown* |

### `frameworks/av`

Based on commit `a4cbc7eac824`.

| Change | Why | By |
|---|---|---|
| Camera2Client: Initialize the surface IDs | After a switch between front and back, an app that uses the original camera API could stay on the last frame of the other camera. | this port |

### `frameworks/base`

Based on commit `a13cf5bff16a`.

| Change | Why | By |
|---|---|---|
| SystemUI: Show the carrier name on Wi-Fi calling in airplane mode | A modem that runs the ePDG tunnel itself never reports IWLAN data registration, so the name stayed empty. | this port |

### `frameworks/native`

Based on commit `2366c0f273df`.

| Change | Why | By |
|---|---|---|
| EGL: Hold the display map lock across the driver call | Some drivers return a different display to each thread when the first calls race. One eglTerminate then closes gralloc for both, and the camera produces green photos. | this port |
| renderengine: Blur the edge extension in the layer color space | The blur reads the image 49 times per pixel. With a Display P3 output and an sRGB layer, every read was converted. Page changes in Settings dropped 5 of 30 frames. Convert the result once instead. | this port |

### `frameworks/opt/telephony`

Based on commit `3e3411c08a55`.

| Change | Why | By |
|---|---|---|
| Show the Wi-Fi calling name without IWLAN data registration | A modem that runs the ePDG tunnel itself reports only the cellular state, which is power off in airplane mode. | this port |
| Stay in service on Wi-Fi calling without IWLAN data registration | The dialer otherwise refuses the call in airplane mode. | this port |

### `hardware/interfaces`

Based on commit `a0221f11248a`.

| Change | Why | By |
|---|---|---|
| Partially revert "Remove android.hardware.light@2.0 HAL" | Keep the interface: the light blob of the Sony tama phones implements it. | this port |

### `hardware/qcom-caf/common`

Based on commit `9ef87ff96333`.

| Change | Why | By |
|---|---|---|
| libqti-perfd-client: Keep the memory clock up during fingerprint use | The fingerprint HAL asks the perf daemon for it, but this library is only a stub. Without it, unlocking is slow. | *unknown* |

### `packages/modules/Connectivity`

Based on commit `7c04d866538e`.

| Change | Why | By |
|---|---|---|
| Tethering: Fix allow clients to use VPN | Look for a new upstream when a VPN connects. | Ido Ben-Hur ([source](https://github.com/crdroidandroid/android_packages_modules_Connectivity/commit/2d41d0225e91)) |
| netbpfload: Do not reboot on failure | Kernel 4.9 cannot load every program. | Doze-off ([source](https://github.com/techyminati/fuck-bpf)) |
| Read traffic counters from xt_qtaguid without BPF | Fall back to /proc when the BPF maps are missing. | koron393 ([source](https://github.com/TrebleDroid/platform_packages_modules_Connectivity/commit/3b7919408db5)) |
| ClatCoordinator: Skip the permission check below kernel 5.10 | The files it checks do not exist there. | Aryan Sinha ([source](https://github.com/techyminati/fuck-bpf)) |
| NetdUpdatable: Return an error instead of aborting | netd decides how to go on. | Alberto Ponces ([source](https://github.com/TrebleDroid/platform_packages_modules_Connectivity/commit/18e503a387a0)) |
| BpfNetMapsUtils: Allow traffic when the firewall maps are missing | The alternative is a crash of the system server. | Doze-off ([source](https://github.com/techyminati/fuck-bpf)) |
| BpfMap: Probe the kernel for batch lookup | ro.bpf.kver_override makes kernel 4.9 look like 5.10, so the version check passed and every per-app data usage read failed. Ask the kernel instead. | this port |
| BpfHandler: Continue when a program does not attach | Turn the aborts into warnings, so that Wi-Fi and mobile data work without the programs kernel 4.9 cannot load. The idea comes from the patches of Pierre-Hugues Husson, Michael Bestas and Aryan Sinha in the set below. The author of this version is not known. | *unknown* ([source](https://github.com/techyminati/fuck-bpf)) |
| Guard the BPF dump and interface helpers against missing maps |  | *unknown* |
| Support missing BPF maps on old kernels | Tolerate maps and programs that do not load. Includes ideas of the set's patches 0004, 0005, 0006 (Doze-off) and 0013 (Doze-off). | Pierre-Hugues Husson ([source](https://github.com/TrebleDroid/platform_packages_modules_Connectivity/commit/20b777bb3ca8)) |

### `packages/modules/DnsResolver`

Based on commit `0aeaf9d222ec`.

| Change | Why | By |
|---|---|---|
| Do not abort when ADnsHelper_init fails | It needs BPF maps that kernel 4.9 may not have. The idea comes from Pierre-Hugues Husson's patch below, which changes another abort. The author of this version is not known. | *unknown* ([source](https://github.com/TrebleDroid/platform_packages_modules_DnsResolver/commit/0581fc9cb079)) |

### `system/apex`

Based on commit `59d83a85755f`.

| Change | Why | By |
|---|---|---|
| Disable O_DIRECT on old kernels | Loop devices on kernels up to 4.19 do not support it reliably. | Pierre-Hugues Husson ([source](https://github.com/TrebleDroid/platform_system_apex/commit/15aad43f0fc5)) |

### `system/bpf`

Based on commit `1787201ef625`.

| Change | Why | By |
|---|---|---|
| Continue when the vendor programs do not load | Kernel 4.9 cannot load all of them. | Pierre-Hugues Husson ([source](https://github.com/TrebleDroid/platform_system_bpf/commit/278a5575065b)) |
| bpfloader: Do not panic on a critical load error | Log it and go on, also when the vendor directory cannot be created. | Pierre-Hugues Husson ([source](https://github.com/TrebleDroid/platform_system_bpf/commit/b219555d0886)) |

### `system/core`

Based on commit `65d661b1a536`.

| Change | Why | By |
|---|---|---|
| Restore libkeyutils | The session keyring for fscrypt v1 needs it. | Michael Bestas ([source](https://github.com/LineageOS/android_system_core/commit/a4ae07ec3b48)) |
| init: Restore the session keyring for fscrypt v1 | Kernel 4.9 has no FS_IOC_ADD_ENCRYPTION_KEY. | Michael Bestas ([source](https://github.com/LineageOS/android_system_core/commit/d6c0ec9dd0b2)) |
| libprocessgroup: Continue when a cgroup cannot be set up | Old kernels lack some controllers. | Yumi Yukimura ([source](https://github.com/LineageOS/android_system_core/commit/c26e5a6ac480)) |

### `system/netd`

Based on commit `fb7e47052620`.

| Change | Why | By |
|---|---|---|
| Do not exit when the BPF setup fails | Networking works without it on kernel 4.9. | ChonDoit ([source](https://github.com/TrebleDroid/platform_system_netd/commit/4bf968c8a3d3)) |
| Do not exit when libnetd_updatable_init fails | Networking works without it on kernel 4.9. | Pierre-Hugues Husson ([source](https://github.com/TrebleDroid/platform_system_netd/commit/3ab83891fbdc)) |

### `system/sepolicy`

Based on commit `50f04a0f2c10`.

| Change | Why | By |
|---|---|---|
| Revert "Remove ION sepolicy" | Kernel 4.9 has no DMA-BUF heaps. Without these rules the graphics, camera, DRM and keymaster HALs cannot allocate memory and the phone does not boot. | this port |

### `system/update_engine`

Based on commit `b12fb307bb2f`.

| Change | Why | By |
|---|---|---|
| Create the retrofit super layout in recovery when there is none | A phone that still has static partitions has no super metadata, and the sideload failed with kInstallDeviceOpenError. Only the target slot is described, so the source slot stays bootable. | this port |

### `system/vold`

Based on commit `98ced3cebfbd`.

| Change | Why | By |
|---|---|---|
| Do not require a /metadata entry in the fstab | GetEntryForMountPoint returns null on phones without that partition, and vold crashed before it could set up encryption. | this port |
| Restore the session keyring for fscrypt v1 | Kernel 4.9 has no FS_IOC_ADD_ENCRYPTION_KEY. | Michael Bestas ([source](https://github.com/LineageOS/android_system_vold/commit/0116ec12234f)) |
