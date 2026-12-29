# Building

This builds LineageOS 24.0 for the Xperia XZ2 Compact from the **official source**, plus the device repositories and patches of this port. The official guide for general questions is [Build for xz2c](https://wiki.lineageos.org/devices/xz2c/build/).

## You need

| | Minimum | Used for these builds |
|---|---|---|
| System | 64-bit Linux, or WSL 2 | WSL 2, Ubuntu |
| Memory | 16 GB plus 32 GB swap | 17 GB plus 35 GB swap |
| Free disk | 300 GB | 961 GB disk |
| Processor | - | 16 threads |

The first build takes several hours. Later builds take minutes.

### Windows only: prepare WSL
In PowerShell, install Ubuntu:

```powershell
wsl --install -d Ubuntu-24.04
```

WSL gets only a part of the memory by default. Create the file `%UserProfile%\.wslconfig` and adjust the first number to your computer, leaving some memory for Windows:

```ini
[wsl2]
memory=20GB
swap=32GB
```

Then run `wsl --shutdown`, open Ubuntu again, and check with `free -g`. All commands below run in Ubuntu. Keep the source on the Linux disk (`~/android`), never under `/mnt/c`: that is very slow and ignores upper and lower case.

## 1. Tools

```bash
sudo apt install bc bison build-essential ccache curl flex g++-multilib gcc-multilib git git-lfs gnupg gperf \
    imagemagick lib32readline-dev lib32z1-dev libdw-dev libelf-dev libgnutls28-dev liblz4-tool libsdl1.2-dev \
    libssl-dev libxml2 libxml2-utils lzop pngcrush protobuf-compiler python3-protobuf rsync schedtool \
    squashfs-tools xsltproc zip zlib1g-dev
mkdir -p ~/bin
curl https://storage.googleapis.com/git-repo-downloads/repo > ~/bin/repo
chmod a+x ~/bin/repo
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
git lfs install
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

## 2. This repository

```bash
git clone https://github.com/yavicosod/xz2c-release ~/xz2c-release
```

## 3. The source

```bash
mkdir -p ~/android/lineage && cd ~/android/lineage
repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs --no-clone-bundle
```

Then add the device repositories and download:

```bash
mkdir -p .repo/local_manifests
cp ~/xz2c-release/manifests/apollo.xml .repo/local_manifests/
repo sync -c -j8 --no-tags --no-clone-bundle
```

`apollo.xml` adds the device tree, the shared `tama-common` tree, the kernel, the vendor files, Sony's telephony helper and the Snapdragon 845 audio, display and media code.

## 4. The patches

```bash
~/xz2c-release/scripts/apply-patches.sh ~/android/lineage
```

The script checks everything first, puts each patched repository on a branch named `xz2c`, and keeps every original author.

**If a patch does not apply**, the official source has moved since this was written. Either fix that patch, or build the exact versions the released ROM was built from:

```bash
repo abandon xz2c
cp ~/xz2c-release/manifests/lineage-pinned.xml .repo/manifests/
repo init -m lineage-pinned.xml
rm .repo/local_manifests/apollo.xml
repo sync -c -j8 --no-tags --no-clone-bundle --force-sync
```

Then run the script again. The pinned manifest already contains the device repositories.

## 5. Signing: keep the public keys
Nothing to do here. The released ROM is signed with Android's public test keys, which are part of the source, and your build uses the same ones. So your build installs over the released ROM, and the released ROM over yours, **without erasing the phone**, as long as:

- the installed ROM is also LineageOS 24.0 from this project, or a build made from it
- the new build has the same or a newer Android security patch date
- your changes do not alter how the data is encrypted or stored

Make a backup anyway.

**The price:** everyone has these keys. Anyone can make an app or update that the phone trusts like its own system. Say so when you share a build, and publish its checksum.

If you want a build that only you can update, make your own keys as the LineageOS page [Signing builds](https://wiki.lineageos.org/signing_builds) describes. Changing between key sets, in either direction, normally means erasing the phone.

## 6. Build

```bash
cd ~/android/lineage
source build/envsetup.sh
breakfast apollo
mka bacon -j8
```

With 16 GB of memory, do not go above `-j8`. If the build is killed without an error message, it ran out of memory: use `-j4` or add swap.

The result is in `out/target/product/apollo/`:

- `lineage-24.0-DATE-UNOFFICIAL-apollo.zip`
- `boot.img`, `dtbo.img`, `vbmeta.img`

Install them with [INSTALL.md](INSTALL.md).

To build again after changes, run `mka bacon -j8`. In a new terminal, run all the commands above. For a clean result, run `m installclean` first.

### If the build fails
The real error is often far above the last line. Look for `FAILED:` and read what follows.

| What you see | Cause and fix |
|---|---|
| It stops without an error, or says `Killed` | Out of memory. Use `-j4` or add swap |
| `CROSS_COMPILE_ARM32 not defined or empty, the compat vDSO will not be built` | Old kernel settings from another kernel or configuration. Delete `out/target/product/apollo/obj/KERNEL_OBJ` and `out/target/product/apollo/obj/DTBO_OBJ`, then build again |
| `already has a branch named xz2c` | The patches were applied before. `repo abandon xz2c` removes them. **It also deletes your own commits on that branch** |
| `FAILED in ...` from the patch script | The official source has moved, see step 4 |
| `missing repository` from the patch script | `repo sync` did not finish. Run it again |

## The vendor files

They belong to Sony, Qualcomm and NXP and are not open source. The vendor repositories hold them ready to use. You can also create them yourself:

- The originals are the ones of LineageOS 22.2, published by [TheMuppets](https://github.com/TheMuppets). `libpn553_fw.so` (64-bit) comes from the official LineageOS 22.2 ZIP.
- Three files are changed so that they work with Android 17. The changes are written in `extract-files.py` of the two device trees (`blob_fixups`). Running those rules on the originals gives the files in the vendor repositories, byte for byte.

## Changing the code

A first change, from start to finish:

1. Find the right place. [HOW-IT-WORKS.md](HOW-IT-WORKS.md) says where each fix is.
2. Edit the file and commit it in that repository with `git commit -a`.
3. Build with `mka bacon -j8`.
4. Back up the phone, then install your ZIP over the ROM as in [INSTALL.md](INSTALL.md#updating). No data is lost if the conditions in step 5 are met.
5. If the phone does not start, go back to the other slot, see [INSTALL.md](INSTALL.md#updating).

`repo sync` does not delete your commits, but it can move you away from them. Keep your work on a branch.

Rules that keep the code easy to share:

- Device-specific changes go to `device/sony/apollo` or `device/sony/tama-common`, not to the platform.
- One commit per change, titled `<component>: <summary>`, with the reason below it. See the [LineageOS commit rules](https://wiki.lineageos.org/how-to/submitting-patches).
- Keep the author when you take a change from someone else.
- To renew a patch after you changed a platform repository:

```bash
cd ~/android/lineage/system/vold
rm ~/xz2c-release/patches/system/vold/*.patch
git format-patch --zero-commit -o ~/xz2c-release/patches/system/vold m/lineage-24.0..HEAD
```

## Sharing your own build

- **Publish the exact kernel source** you built from. The GPL requires that.
- Fork the repositories you changed, and put your account name in `manifests/apollo.xml`.
- Give it another name, so that nobody takes it for this one, and list what you changed.
- Keep the credits, and say that it is signed with the public keys.
- Install the exact file yourself before you share it, and publish its checksum.
- Set `BUILD_USERNAME`, `BUILD_HOSTNAME`, `KBUILD_BUILD_USER` and `KBUILD_BUILD_HOST` before you build. Otherwise your user and computer name end up in the ROM.

## Where the pieces come from

| Path | Repository |
|---|---|
| `device/sony/apollo` | `android_device_sony_apollo` |
| `device/sony/tama-common` | `android_device_sony_tama-common` |
| `kernel/sony/sdm845` | `android_kernel_sony_sdm845` |
| `vendor/sony/apollo` | `proprietary_vendor_sony_apollo` |
| `vendor/sony/tama-common` | `proprietary_vendor_sony_tama-common` |

All five use the branch `lineage-24.0-xz2c`.
