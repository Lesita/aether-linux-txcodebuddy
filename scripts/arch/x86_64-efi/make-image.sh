#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Assemble a bootable GPT disk image for x86-64 UEFI firmware.
#
# Layout:
#   GPT
#   [1] EFI System Partition  EF00  FAT32  (GRUB EFI app, kernel, recovery
#       initramfs, menu, and the installation package pool/manifest)
#   [2] Aether root filesystem 8300  ext4  (provisioned + persistent packages)
#
# Requires: sgdisk (gdisk), mkfs.vfat (dosfstools), mcopy (mtools),
#           grub-mkimage (grub-efi-amd64-bin), mke2fs (e2fsprogs).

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

for tool in sgdisk mkfs.vfat mcopy mke2fs truncate dd awk; do
    need "$tool"
done

# The bootloader comes from sources/upstream/grub-*.tar.xz via `make grub`.
grub_mkimage="${GRUB_MKIMAGE:-$ROOT/bootstrap/toolchain/grub/bin/grub-mkimage}"
[[ -x "$grub_mkimage" ]] || die "grub-mkimage not built: $grub_mkimage (run 'make grub')"

kernel_image="$ROOT/${KERNEL_IMAGE}"
if [[ ! -f "$kernel_image" ]]; then
    die "Kernel image not found: $kernel_image (build the kernel first)"
fi

out_dir="$ROOT/$OUTPUT_DIR"
work_dir="$out_dir/.work-x86_64-efi"
esp_dir="$work_dir/esp"
esp_image="$work_dir/esp.img"
rootfs_image="$work_dir/rootfs.img"
image="$out_dir/$IMAGE_NAME"

rm -rf "$work_dir"
mkdir -p "$esp_dir/EFI/BOOT" "$esp_dir/EFI/AETHER" "$out_dir"

log "Staging EFI System Partition"
cp "$kernel_image" "$esp_dir/$KERNEL_ESP_PATH"
cp "$ROOT/boot/grub/grub.cfg" "$esp_dir/$GRUB_CFG_ESP_PATH"

log "Building recovery initramfs"
"$SCRIPT_DIR/make-recovery-initramfs.sh"
cp "$ROOT/$OUTPUT_DIR/recovery.cpio.gz" "$esp_dir/$RECOVERY_INITRAMFS"

log "Building package pool and installing OS packages"
"$ROOT/scripts/packages.sh" all
"$ROOT/scripts/packages.sh" verify
"$ROOT/scripts/packages.sh" stage "$esp_dir/$PACKAGE_DVD_PATH"

read -r -a grub_modules <<< "$GRUB_MODULES"
"$grub_mkimage" \
    --format x86_64-efi \
    --output "$esp_dir/$BOOTX64_PATH" \
    --prefix "$GRUB_PREFIX" \
    --config "$ROOT/boot/grub/embed.cfg" \
    "${grub_modules[@]}"
log "Built EFI application: $BOOTX64_PATH"

esp_sectors=$(( ESP_SIZE_MB * 1024 * 1024 / SECTOR_SIZE ))
truncate -s $(( esp_sectors * SECTOR_SIZE )) "$esp_image"
mkfs.vfat -F 32 -n "$ESP_LABEL" "$esp_image" >/dev/null
mcopy -i "$esp_image" -s "$esp_dir/EFI" ::/

log "Creating disk layout"
truncate -s $(( IMAGE_SIZE_MB * 1024 * 1024 )) "$image"
sgdisk --zap-all "$image" >/dev/null 2>&1 || true
sgdisk -og "$image" >/dev/null
sgdisk -n "1:${PART_START_SECTOR}:+${esp_sectors}" \
       -t 1:ef00 -u "1:${ESP_PARTUUID}" -c 1:"Aether ESP" "$image" >/dev/null
sgdisk -n 2:0:0 -t 2:8300 -u "2:${ROOT_PARTUUID}" \
       -c 2:"Aether Root" "$image" >/dev/null
sgdisk -v "$image" >/dev/null

esp_start=$(sgdisk -i 1 "$image" | awk '/^First sector/ {print $3}')
root_start=$(sgdisk -i 2 "$image" | awk '/^First sector/ {print $3}')
root_last=$(sgdisk -i 2 "$image" | awk '/^Last sector/ {print $3}')
root_sectors=$(( root_last - root_start + 1 ))

log "Creating root filesystem (ext4, from rootfs/)"
# /init mounts devtmpfs, procfs and sysfs on /dev, /proc and /sys; if the
# skeleton is missing the kernel boots and then hangs with no login prompt.
for d in dev proc sys; do
    [[ -d "$ROOT/rootfs/$d" ]] ||
        die "rootfs/$d missing: the image would not boot (run 'make rootfs')"
done
truncate -s $(( root_sectors * SECTOR_SIZE )) "$rootfs_image"
mke2fs -q -F -t ext4 -d "$ROOT/rootfs" -L "$ROOT_LABEL" "$rootfs_image"

log "Writing partitions to $image"
dd if="$esp_image"    of="$image" bs="$SECTOR_SIZE" seek="$esp_start"  conv=notrunc status=none
dd if="$rootfs_image" of="$image" bs="$SECTOR_SIZE" seek="$root_start" conv=notrunc status=none

manifest="$out_dir/${IMAGE_NAME%.img}.manifest.txt"
cat > "$manifest" <<EOF
Aether Linux x86_64 UEFI image
Image:        $image
Size:         ${IMAGE_SIZE_MB} MiB
ESP:          sector $esp_start, ${ESP_SIZE_MB} MiB, PARTUUID $ESP_PARTUUID
Root:         sector $root_start, ${root_sectors} sectors, PARTUUID $ROOT_PARTUUID
Kernel:       $KERNEL_ESP_PATH
Bootloader:   $BOOTX64_PATH
Recovery:     $RECOVERY_INITRAMFS (rdinit=$RECOVERY_INIT)
Package DVD:  $PACKAGE_DVD_PATH (pool/ + manifest.txt)
Boot cmdline: $BOOT_CMDLINE
EOF

log "Image ready: $image"
log "Manifest:    $manifest"
