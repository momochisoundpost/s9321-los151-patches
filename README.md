# LineageOS 15.1 (Android 8.1.0 Oreo) Patches for Wiko Highway 4G (`s9321`)

Companion patchset, local manifest, and Docker build environment for running **LineageOS 15.1 (Android 8.1.0 Oreo)** on the **Wiko Highway 4G (`s9321` / board `ceres`, NVIDIA Tegra 4i `T148` / `SL460N`)**.

---

## Repositories (`lineage-15.1` branch)

All 4 device-specific repositories live under `momochisoundpost` on the **`lineage-15.1`** branch (`main` remains the untouched CM-13.0 / Android 6.0.1 baseline):

| Repository | Path in Tree | Branch | Description |
| --- | --- | --- | --- |
| [android_kernel_wiko_s9321](https://github.com/momochisoundpost/android_kernel_wiko_s9321/tree/lineage-15.1) | `kernel/wiko/s9321` | `lineage-15.1` | Linux `3.4.65-twistlickdip` kernel with Oreo backports |
| [android_device_wiko_s9321](https://github.com/momochisoundpost/android_device_wiko_s9321/tree/lineage-15.1) | `device/wiko/s9321` | `lineage-15.1` | Device tree, HIDL manifests, `LD_SHIM_LIBS` shims, `PowerPlanSettings`, tuning |
| [proprietary_vendor_wiko_s9321](https://github.com/momochisoundpost/proprietary_vendor_wiko_s9321/tree/lineage-15.1) | `vendor/wiko/s9321` | `lineage-15.1` | Unmodified proprietary vendor blobs (never `patchelf`d) |
| [android_hardware_nvidia_power](https://github.com/momochisoundpost/android_hardware_nvidia_power/tree/lineage-15.1) | `hardware/nvidia/power` | `lineage-15.1` | Tegra 4i Power HAL (`power@1.0`, launch/touch/GPU boost, PowerPlan, DT2W) |

---

## Key Port Highlights

- **Kernel `3.4.65-twistlickdip` Oreo Backports:**
  - `CONFIG_SECCOMP` + `CONFIG_SECCOMP_FILTER` + `TSYNC` + ARM `SIGSYS` ABI fix
  - `__NR_getrandom` (`384` on ARM32) & `CONFIG_ARCH_MMAP_RND_BITS` (`/proc/sys/vm/mmap_rnd_bits`)
  - 3-node Android Binder (`/dev/binder`, `/dev/hwbinder`, `/dev/vndbinder`), `BINDER_TYPE_FDA` FD-leak fix, and dead `node->proc->context` NULL-deref fix
  - SELinux v30 `POLICYDB_VERSION_XPERMS_IOCTL` wire format + Dirty COW (`CVE-2016-5195`) fix
  - `CONFIG_NETFILTER_XT_MATCH_QTAGUID` enabled (`/proc/net/xt_qtaguid`)
  - Toggleable no-wakelock doze-mode Double-Tap-to-Wake (`dt2w_enable`) on Synaptics DSX I2C (`1-0039`)
- **Hardware & Subsystems:**
  - **Graphics / Display:** 1080x1920 @ 60 Hz via `HWC2On1Adapter` (`composer@2.1`), 32-bit passthrough `allocator@2.0`, `Gralloc0Mapper` Tegra `NvNativeHandle` owner reset, `DONT_USE_FENCE_SYNC`, `composite-always` HWC policy, `1ms/1ms` DispSync offsets
  - **Media / Audio / Camera:** 1080p HW OMX H.264 encode/decode, MAX98090 audio (`audio@2.0`, FAST output, VoIP/WhatsApp ULP AVP crash fix), 16 MP / 8 MP Camera (`camera.provider@2.4`, JPEG capture + 1080p HW video recording)
  - **Connectivity & RIL:** BCM43341 Wi-Fi (`wifi@1.0`, `wificond` Linux 3.4 MAC & 16-bit bitrate fallbacks), Bluetooth (`bluetooth@1.0`), GPS (`gnss@1.0`), Icera i500 LTE RIL (`libril` v9 legacy compat + `*#06#` Dialer null-guard)
  - **UX & Internet-First Features:**
    - microG `FAKE_PACKAGE_SIGNATURE` signature spoofing
    - 202 modern root CA certificates (`system/ca-certificates`)
    - Capacitive Menu short-press = Recents / long-press = Menu + optional virtual navbar toggle
    - Toggleable Tap-to-Wake (DT2W), Status Bar / Lockscreen DT2S, Volume-Up wake
    - Bottom-2/3 three-finger swipe-down screenshot with `InputDispatcher::pilferMonitorPointers` touch cancellation
    - `PowerPlanSettings` (Performance / Balanced / Battery) integrated in Battery settings
    - Trust warnings default-off (`TRUST_WARN_ROOT` only) to avoid noisy boot alerts while keeping Trust UI intact

---

## Included Patches (`35` commits across `15` repositories)

| Repository | Patches | Summary |
| --- | :---: | --- |
| `frameworks/av` | 2 | `omx@1.0-service` `media` group, HAL1 non-metadata video mode, & `CameraHardwareInterface` null callback/window guards (fixes HAL1 Flashlight/Torch crash) |
| `frameworks/base` | 8 | microG sig-spoof, Menu->Recents default, `/dev/alarm` fallback, `NetworkPolicyManagerService` `finally`, low-RAM flat scrim, 4-icon status bar cap, 3-finger bottom-2/3 screenshot |
| `frameworks/native` | 2 | `DONT_USE_FENCE_SYNC` + `eglClientWaitSyncKHR` fallback, `InputDispatcher::pilferMonitorPointers` |
| `hardware/broadcom/wlan` | 1 | Non-fatal nl80211 vendor multicast group for Linux 3.4 |
| `hardware/interfaces` | 6 | `sensors@1.0` v1.1 compat, `graphics.mapper@2.0` Tegra handle owner reset, `camera.device@1.0` release fix, `camera.provider@2.4` `wakelock`/`media` groups, `gnss@1.0` NMEA null-termination |
| `hardware/ril` | 1 | Legacy RIL v9 voice/data reg state & SIM card status compat |
| `lineage-sdk` | 1 | Default Trust warnings mask to `TRUST_WARN_ROOT` |
| `packages/apps/Dialer` | 1 | Guard null `deviceId` in `*#06#` IMEI dialog |
| `packages/apps/LineageParts` | 5 | On-screen navbar toggle, Menu->Recents default, 3-finger screenshot toggle & summary, Trust warning mask default |
| `packages/apps/Trebuchet` | 2 | Disable all-apps radial gradient shader, guard `ColorExtractionService` `SecurityException` |
| `system/ca-certificates` | 1 | Add 68 modern root CA certificates (202 total) |
| `system/connectivity/wificond` | 2 | Linux 3.4 `SIOCGIFHWADDR` MAC fallback & 16-bit `NL80211_RATE_INFO_BITRATE` fallback |
| `system/core` | 1 | Initialize `fs_mgr` `max_comp_streams = -1` so ZRAM works on Linux 3.4 |
| `system/netd` | 1 | Disable `FRA_UID_RANGE` ip rule attribute for Linux 3.4 |
| `vendor/lineage` | 1 | Add `privapp-permissions` entry for `com.cyanogenmod.trebuchet` |

---

## Large Binary Assets (Not Stored in Git)

To keep this repository lightweight and fast to clone, two large prebuilt binary assets are excluded from git patches and should be fetched directly from upstream before building:

### 1. Android System WebView `100.0.4896.127` (ARM32 — Required for Tegra 4i GLES 2.0)

> **Why `100.0.4896.127`?** NVIDIA Tegra 4i (`T148`) only supports **OpenGL ES 2.0**. Newer Chromium WebView releases (e.g. `138.x`) require GLES 3.0+ features in Skia/GrContext and crash or burn CPU on Tegra 4i. LineageOS prebuilt ARM32 WebView **`100.0.4896.127`** (`minSdkVersion=23`, built APK `76.74 MiB` with uncompressed `libwebviewchromium.so`) is the newest tested GLES 2.0-clean WebView on this hardware.

- **Target path:** `external/chromium-webview/prebuilt/arm/webview.apk`
- **Upstream source:** `LineageOS/android_external_chromium-webview_prebuilt_arm` (commit for `100.0.4896.127`)
- **Expected SHA-256:** `ef1ef7f8ab6dd08c61794cd2e76ae719f085362436b47908ce61aace0d99d464`

```bash
# Replace external/chromium-webview/prebuilt/arm/webview.apk with LineageOS 100.0.4896.127 ARM32 APK, then verify:
echo "ef1ef7f8ab6dd08c61794cd2e76ae719f085362436b47908ce61aace0d99d464  external/chromium-webview/prebuilt/arm/webview.apk" | sha256sum -c -
```

### 2. Google Noto Color Emoji `v2.047` (Unicode 16)

- **Target path:** `external/noto-fonts/emoji/NotoColorEmoji.ttf`
- **Upstream source:** `https://github.com/googlefonts/noto-emoji/raw/v2.047/fonts/NotoColorEmoji.ttf` (`10.15 MiB` / `10,643,852` bytes)
- **Expected SHA-256:** `39ee3c587e10e89669b9ff32703261d10d5f9c4dd5ad147b6b5a1c5200591817`

```bash
curl -fL "https://github.com/googlefonts/noto-emoji/raw/v2.047/fonts/NotoColorEmoji.ttf" \
  -o external/noto-fonts/emoji/NotoColorEmoji.ttf
echo "39ee3c587e10e89669b9ff32703261d10d5f9c4dd5ad147b6b5a1c5200591817  external/noto-fonts/emoji/NotoColorEmoji.ttf" | sha256sum -c -
```

---

## Build Instructions

### 1. Build the Ubuntu 18.04 Docker Container

```bash
docker build -t s9321-los151-builder:latest -f docker/Dockerfile.los151 docker/
```

### 2. Sync LineageOS 15.1 + Local Manifest

```bash
mkdir -p ~/los151 && cd ~/los151
repo init -u https://github.com/LineageOS/android.git -b lineage-15.1 --depth=1
mkdir -p .repo/local_manifests
cp /path/to/s9321-los151-patches/local_manifests/s9321.xml .repo/local_manifests/s9321.xml
repo sync -c --no-tags --no-clone-bundle -j$(nproc)
```

### 3. Apply All Patches & Optional Binary Assets

```bash
/path/to/s9321-los151-patches/apply_patches.sh ~/los151
# (Optional) Download WebView 100.0.4896.127 and NotoColorEmoji.ttf v2.047 as shown above
```

### 4. Build `boot.img` & `system.img`

> **Partition Budgets:** `boot.img <= 8 MiB` (`8,388,608` B) and `system.img <= 896 MiB` (`939,524,096` B).

```bash
docker run --rm -it -v ~/los151:/src s9321-los151-builder:latest bash -c '
  source build/envsetup.sh
  breakfast s9321
  mka bootimage systemimage -j$(nproc)
'
```
