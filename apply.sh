#!/bin/bash

cd art
echo "Applying patches to art"
git am --signoff < ~/s5neolte_patches/art/0001-art-Conditionally-remove-version-check-for-memfd_cre.patch
cd ../frameworks/av
echo "Applying patches to av"
git am --signoff < ~/s5neolte_patches/frameworks_av/0001-Camera-Restore-camera-HALv1-support-1-2.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0002-Revert-Camera-Remove-old-recording-path-support.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0003-Camera-Add-extensions-to-CameraClient.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0004-nuplayer-Avoid-crash-when-codec-fails-to-load.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0005-camera-Don-t-segfault-if-we-get-a-NULL-parameter.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0006-stagefright-omx-Don-t-signal-dataspace-change-on-leg.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0007-stagefright-ACodec-Resolve-empty-vendor-parameters-u.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0008-libstagefright-Free-buffers-on-observer-died.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0009-libstagefright-use-64-bit-usage-for-native_window_se.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0010-camera-include-Don-t-override-possible-overlayed-hea.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0011-Camera-check-metadata-type-before-releasing-frame.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0012-stagefright-add-changes-related-to-high-framerates-i.patch
git am --signoff < ~/s5neolte_patches/frameworks_av/0013-Camera-Add-support-for-preview-frame-fd.patch
cd ../base
echo "Applying patches to frameworks/base"
git am --signoff < ~/s5neolte_patches/frameworks_base/0001-Revert-SystemUI-Use-AVCProfileMain-for-screen-record.patch
git am --signoff < ~/s5neolte_patches/frameworks_base/0002-Location.java-Adding-1024-weeks-for-chips-with-GPSRo.patch
git am --signoff < ~/s5neolte_patches/frameworks_base/0003-Camera-Restore-camera-HALv1-support-2-2.patch
git am --signoff < ~/s5neolte_patches/frameworks_base/0004-CameraServiceProxy-Loosen-UID-check-conditionally.patch
git am --signoff < ~/s5neolte_patches/frameworks_base/0005-Revert-BACKPORT-Introduce-InputMethodSubtypeSafeList.patch
cd ../../hardware/libhardware
echo "Applying patches to hardware/libhardware"
git am --signoff < ~/s5neolte_patches/hardware_libhardware/0001-No-need-to-update-devices-when-they-are-the-same-as-.patch
git am --signoff < ~/s5neolte_patches/hardware_libhardware/0002-Distinguish-input-and-output-profile-proxy-when-dump.patch
cd ../lineage/interfaces
echo "Applying patches to hardware/lineage/interfaces"
git am --signoff < ~/s5neolte_patches/hardware_lineage_interfaces/0001-camera-Fix-build-for-S.patch
cd ../../../packages/modules/adb
echo "Applying patches to packages/modules/adb"
git am --signoff < ~/s5neolte_patches/packages_modules_adb/0001-adb-Bring-back-support-for-legacy-FunctionFS.patch
cd ../../../system/bpf
echo "Applying patches to system/bpf"
git am --signoff < ~/s5neolte_patches/system_bpf/0001-Ignore-bpf-errors-for-4.9-kernels.patch
git am --signoff < ~/s5neolte_patches/system_bpf/0002-Bring-back-isBpfSupported-method-but-using-ro.kernel.patch
cd ../bt
echo "Applying patches to system/bt"
git am --signoff < ~/s5neolte_patches/system_bt/0001-Revert-Bluetooth-HFP-Use-WBS-by-default-1-5.patch
cd ../core
echo "Applying patches to system/core"
git am --signoff < ~/s5neolte_patches/system_core/0001-Camera-Add-feature-extensions.patch
cd ../netd
echo "Applying patches to system/netd"
git am --signoff < ~/s5neolte_patches/system_netd/0001-Revert-the-removal-of-non-BPF-network-traffic-monito.patch
cd ../../
