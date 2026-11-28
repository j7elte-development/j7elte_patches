#!/usr/bin/env bash
#
# apply-patches.sh - apply the local patch set to a ROM source tree.
#
# Each subdirectory of this script's directory is a component named after its
# ROM repository (e.g. android_frameworks_base). The patches inside are applied
# in filename order to the matching source path in the ROM tree.
#
# Usage:
#   ./apply-patches.sh <rom-root> [--dry-run] [--keep-going] [--component NAME]
#   ./apply-patches.sh --list
#
# Examples:
#   ./apply-patches.sh ~/android/lineage
#   ./apply-patches.sh ~/android/lineage --dry-run
#   ./apply-patches.sh ~/android/lineage -c android_frameworks_base
#
set -uo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

DRY_RUN=0
KEEP_GOING=0
LIST_ONLY=0
ROM_ROOT="${ROM_ROOT:-}"
declare -a COMPONENTS=()

usage() {
    sed -n '3,17p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

# Map a patch component directory to its path inside the ROM tree.
target_path_for() {
    case "$1" in
        android_art)                          echo "art" ;;
        android_packages_modules_adb)         echo "packages/modules/adb" ;;
        android_frameworks_base)              echo "frameworks/base" ;;
        android_frameworks_av)                echo "frameworks/av" ;;
        android_frameworks_native)            echo "frameworks/native" ;;
        android_frameworks_opt_telephony)     echo "frameworks/opt/telephony" ;;
        android_device_samsung_j7elte)        echo "device/samsung/j7elte" ;;
        android_device_samsung_universal7580-common)
                                              echo "device/samsung/universal7580-common" ;;
        android_hardware_samsung)             echo "hardware/samsung" ;;
        android_hardware_lineage_interfaces)  echo "hardware/lineage/interfaces" ;;
        android_vendor_lineage)               echo "vendor/lineage" ;;
        android_hardware_samsung_slsi_exynos) echo "hardware/samsung_slsi/exynos" ;;
        android_hardware_samsung_slsi_exynos5)     echo "hardware/samsung_slsi/exynos5" ;;
        android_hardware_samsung_slsi_exynos7580)  echo "hardware/samsung_slsi/exynos7580" ;;
        android_hardware_samsung_slsi_openmax)     echo "hardware/samsung_slsi/openmax" ;;
        android_kernel_samsung_universal7580) echo "kernel/samsung/universal7580" ;;
        *)  # android_<top>_<rest...> -> <top>/<rest...>
            local c="${1#android_}"
            printf '%s/%s\n' "${c%%_*}" "${c#*_}" ;;
    esac
}

component_selected() {
    (( ${#COMPONENTS[@]} == 0 )) && return 0
    local c
    for c in "${COMPONENTS[@]}"; do
        [[ "$c" == "$1" ]] && return 0
    done
    return 1
}

# apply_one <target-dir> <patch-file>
# Returns 0 when applied, 2 when already applied, 1 on failure.
apply_one() {
    local target="$1" patch="$2" name
    name=$(basename "$patch")

    if git -C "$target" rev-parse --git-dir >/dev/null 2>&1; then
        if git -C "$target" apply --reverse --check "$patch" >/dev/null 2>&1; then
            echo "  skip   $name (already applied)"
            return 2
        fi
        if git -C "$target" apply --check "$patch" >/dev/null 2>&1; then
            if (( DRY_RUN )); then
                echo "  would  $name"
                return 0
            fi
            if git -C "$target" apply "$patch"; then
                echo "  apply  $name"
                return 0
            fi
        fi
        if (( DRY_RUN )); then
            echo "  check  $name (does not apply as-is)"
            return 3
        fi
        if git -C "$target" apply --3way "$patch" >/dev/null 2>&1; then
            echo "  3way   $name"
            return 0
        fi
        echo "  ERROR  $name (does not apply, resolve manually)"
        return 1
    fi

    # Not a git checkout: fall back to patch(1).
    if patch -p1 -d "$target" --dry-run --reverse --forward -s -i "$patch" >/dev/null 2>&1; then
        echo "  skip   $name (already applied)"
        return 2
    fi
    if (( DRY_RUN )); then
        if patch -p1 -d "$target" --dry-run --forward -s -i "$patch" >/dev/null 2>&1; then
            echo "  would  $name"
            return 0
        fi
        echo "  check  $name (does not apply as-is)"
        return 3
    fi
    if patch -p1 -d "$target" --forward -s -i "$patch"; then
        echo "  apply  $name"
        return 0
    fi
    echo "  ERROR  $name (does not apply, resolve manually)"
    return 1
}

while (( $# )); do
    case "$1" in
        -n|--dry-run)    DRY_RUN=1 ;;
        -k|--keep-going) KEEP_GOING=1 ;;
        -c|--component)  COMPONENTS+=("${2:?--component needs an argument}"); shift ;;
        -l|--list)       LIST_ONLY=1 ;;
        -h|--help)       usage; exit 0 ;;
        -*)              echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
        *)               ROM_ROOT="$1" ;;
    esac
    shift
done

if (( LIST_ONLY )); then
    for dir in "$SCRIPT_DIR"/*/; do
        [[ -d "$dir" ]] || continue
        shopt -s nullglob
        files=("$dir"*.patch)
        shopt -u nullglob
        (( ${#files[@]} )) || continue
        name=$(basename "$dir")
        printf '%-42s %-34s %d patch(es)\n' "$name" "$(target_path_for "$name")" "${#files[@]}"
    done
    exit 0
fi

if [[ -z "$ROM_ROOT" ]]; then
    echo "error: no ROM root given" >&2
    usage >&2
    exit 2
fi
if [[ ! -d "$ROM_ROOT" ]]; then
    echo "error: $ROM_ROOT is not a directory" >&2
    exit 2
fi

applied=0
skipped=0
failed=0
for dir in "$SCRIPT_DIR"/*/; do
    [[ -d "$dir" ]] || continue
    name=$(basename "$dir")
    component_selected "$name" || continue

    mapfile -t patches < <(find "$dir" -maxdepth 1 -name '*.patch' | sort)
    (( ${#patches[@]} )) || continue

    target="$ROM_ROOT/$(target_path_for "$name")"
    echo "== $name -> ${target#"$ROM_ROOT"/} (${#patches[@]} patches)"
    pending=0
    if [[ ! -d "$target" ]]; then
        echo "  ERROR  source path missing, wrong ROM root?" >&2
        failed=$((failed + 1))
        (( KEEP_GOING )) || break
        continue
    fi

    for p in "${patches[@]}"; do
        apply_one "$target" "$p"
        rc=$?
        case $rc in
            0) applied=$((applied + 1))
               pending=$((pending + 1)) ;;
            2) skipped=$((skipped + 1)) ;;
            3) if (( pending > 0 )); then
                   echo "  assume $(basename "$p") (needs the patches above)"
                   pending=$((pending + 1))
               else
                   failed=$((failed + 1))
               fi ;;
            *) failed=$((failed + 1))
               if (( ! KEEP_GOING )); then break 2; fi ;;
        esac
    done
done

echo
if (( failed )); then
    echo "finished: $applied applied, $skipped already applied, $failed failed" >&2
    exit 1
fi
if (( DRY_RUN )); then
    echo "dry run finished: $applied applicable, $skipped already applied, nothing modified"
else
    echo "finished: $applied applied, $skipped already applied"
    echo "rebuild the affected components (e.g. 'm frameworks' or 'mka bacon')"
fi
