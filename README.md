# Patches for j7elte / universal7580 on LineageOS-Revived 19.1

Combined patch set for building and booting LineageOS 19.1 on the Samsung
Galaxy J7 2015 (`j7elte`) and the other Exynos 7580 devices that use the
`j7elte-development` kernel and hardware trees.

It merges the legacy-kernel patches originally maintained for s5neolte
(k9100ii / Lost-Entrepreneur439) with the j7elte-specific fixes from
html6405's tree (curated by NullCode1337). Patches that were duplicated,
Qualcomm-only, or superseded by the 19.1 sources have been dropped.

## Usage

```sh
# list components and their target repositories
./apply-patches.sh --list

# check what would happen without touching the tree
./apply-patches.sh /path/to/lineage --dry-run

# apply everything
./apply-patches.sh /path/to/lineage

# apply one component only
./apply-patches.sh /path/to/lineage -c android_frameworks_av
```

Each component directory is named after the ROM repository and its patches are
applied in filename order. Patches that are already applied are skipped
automatically (reverse-apply check), so the script is safe to re-run.

`android_frameworks_av` is applied before `android_frameworks_base`; the HAL1
[2/2] patch needs the recording-path revert from `frameworks/av` to build.
Within `android_system_bpf`, `0001` must run before `0002`.

## Components

| Component | Target | Contents |
|---|---|---|
| `android_art` | `art` | memfd version-check workaround (old kernel) |
| `android_build_soong` | `build/soong` | **compile fix**: put the module header jar first on the sharded javac classpath (`HwAudioSource` cannot resolve `activeConfig`) |
| `android_frameworks_av` | `frameworks/av` | camera HAL1 restore + recording path, HAL1 metadata/format fixes, OMX/stagefright robustness |
| `android_frameworks_base` | `frameworks/base` | camera HAL1 [2/2], GPS rollover, vendor-mismatch warning, home-key wake, LocationResult, **compile fix**: drop the standalone contexthub dependency, InputMethodSubtypeSafeList revert |
| `android_frameworks_native` | `frameworks/native` | SurfaceFlinger post-render cleanup guard (auto-skipped on LineageOS-Revived, which already has it) |
| `android_hardware_libhardware` | `hardware/libhardware` | legacy audio device/profile proxies |
| `android_hardware_lineage_interfaces` | `hardware/lineage/interfaces` | **compile fixes**: `<fcntl.h>` for the legacy camera HAL and `media_plugin_headers` for `<media/hardware/HardwareAPI.h>` |
| `android_packages_modules_adb` | `packages/modules/adb` | legacy FunctionFS support |
| `android_system_bpf` | `system/bpf` | ignore BPF errors on old kernels / restore `isBpfSupported()` |
| `android_system_bt` | `system/bt` | revert HFP WBS-by-default |
| `android_system_core` | `system/core` | camera feature extensions |
| `android_system_netd` | `system/netd` | restore non-BPF traffic monitoring |
| `android_vendor_lineage` | `vendor/lineage` | **compile fix**: create the generated-kernel-headers output directory before `headers_install` on a clean tree |

## Compile-critical patches

These four fix build failures on a clean LineageOS-Revived 19.1 tree and must
not be dropped:

- `android_build_soong/0001-java-header-jar-first.patch`
- `android_frameworks_base/0006-drop-contexthub-dependency.patch`
- `android_hardware_lineage_interfaces/0002-camera-legacy-media-plugin-headers.patch`
- `android_vendor_lineage/0001-generated-kernel-includes-create-output-dir.patch`

## Notes

- The HAL1 camera patches (`android_frameworks_av/00`, `02` and
  `android_frameworks_base/0001`) replace the older s5neolte series, which no
  longer applies to 19.1.
- `android_frameworks_av/03` and `04` are the s5neolte camera-specific patches
  that html6405's set does not carry. `04` must be applied after `00`.
- Qualcomm-only patches (dataspace signalling, preview-frame-fd, camera HAL
  extensions) and patches already present in the 19.1 base (AVCProfileMain
  revert, Location 1024 weeks) were removed.
- `android_frameworks_native/0001` is harmless on trees that already carry the
  change; the script detects and skips it.
