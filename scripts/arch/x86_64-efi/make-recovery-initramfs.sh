#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Build the Aether Linux recovery initramfs for x86-64.
#
# Contents: static busybox, applet symlinks, and the recovery/ management
# scripts. The image assembler copies the result to the ESP as
# EFI/AETHER/recovery.cpio.gz; GRUB boots it with rdinit=/recovery/init.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../lib/common.sh
source "$SCRIPT_DIR/../../lib/common.sh"

load_config
# shellcheck source=../../../config/arch/x86_64-efi.conf
source "$ROOT/config/arch/x86_64-efi.conf"

need() {
    command -v "$1" >/dev/null 2>&1 || die "Required tool not found: $1"
}
for tool in cpio gzip find sort ln cp chmod; do
    need "$tool"
done

if [[ "${BUSYBOX_BINARY:-rootfs/bin/busybox}" = /* ]]; then
    busybox_bin="${BUSYBOX_BINARY}"
else
    busybox_bin="$ROOT/${BUSYBOX_BINARY:-rootfs/bin/busybox}"
fi
if [[ ! -x "$busybox_bin" ]]; then
    die "Static BusyBox not found: $busybox_bin (run 'make rootfs' first)"
fi

work_dir="$ROOT/$OUTPUT_DIR/.work-recovery"
stage="$work_dir/root"
output="$ROOT/$OUTPUT_DIR/recovery.cpio.gz"

rm -rf "$work_dir"
mkdir -p "$stage/bin" "$stage/sbin" "$stage/usr/bin" "$stage/usr/sbin" \
         "$stage/recovery" "$stage/proc" "$stage/sys" "$stage/dev" \
         "$stage/mnt/aether" "$stage/dev/pts" "$stage/dev/shm"

cp "$busybox_bin" "$stage/bin/busybox"

read -r -a applets <<< "$RECOVERY_APPLETS"
for applet in "${applets[@]}"; do
    ln -sf busybox "$stage/bin/$applet"
done

read -r -a sbin_applets <<< "$RECOVERY_SBIN_APPLETS"
for applet in "${sbin_applets[@]}"; do
    ln -sf ../bin/busybox "$stage/sbin/$applet"
done

for script in init lib.sh menu.sh info.sh tabs.sh mount.sh firmware.sh packages.sh; do
    cp "$ROOT/recovery/$script" "$stage/recovery/$script"
done
# The package installer is shared with the host-side package tool.
cp "$ROOT/packages/installer.sh" "$stage/recovery/installer.sh"
chmod +x "$stage/recovery/"*

log "Building recovery initramfs from $busybox_bin"
(
    cd "$stage"
    # cpio --reproducible zeroes inode/device numbers but keeps mtimes, so the
    # mtimes are pinned here; otherwise every rebuild produces a new archive.
    find . -exec touch -h -d "@${SOURCE_DATE_EPOCH:-1700000000}" {} +
    find . -print0 | sort -z | cpio --null -o -H newc --reproducible --quiet
) | gzip -n -9 > "$output"

log "Recovery initramfs ready: $output"
