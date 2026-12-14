#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Assemble the Aether Linux installation DVD (UEFI El Torito ISO 9660).
#
# Contents:
#   /EFI/BOOT/BOOTX64.EFI   GRUB EFI application (embedded config)
#   /EFI/AETHER/vmlinuz     kernel image
#   /EFI/AETHER/grub.cfg    menu
#   /EFI/AETHER/recovery.cpio.gz
#   /EFI/AETHER/packages/   package pool + manifest (all three classes)
#   /aether/version         media identity
#
# Requires: xorriso, mkfs.vfat, mcopy, grub-mkimage.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../lib/common.sh
source "$SCRIPT_DIR/../../lib/common.sh"

load_config
# shellcheck source=../../../config/arch/x86_64-efi.conf
source "$ROOT/config/arch/x86_64-efi.conf"

for tool in xorriso mkfs.vfat mcopy; do
    command -v "$tool" >/dev/null 2>&1 || die "Required tool not found: $tool"
done

# The bootloader comes from sources/upstream/grub-*.tar.xz via `make grub`.
grub_mkimage="${GRUB_MKIMAGE:-$ROOT/bootstrap/toolchain/grub/bin/grub-mkimage}"
[[ -x "$grub_mkimage" ]] || die "grub-mkimage not built: $grub_mkimage (run 'make grub')"

kernel_image="$ROOT/${KERNEL_IMAGE}"
[[ -f "$kernel_image" ]] || die "Kernel image not found: $kernel_image (run 'make kernel' first)"

work="$ROOT/$OUTPUT_DIR/.work-iso"
iso_root="$work/root"
esp_img="$work/efiboot.img"
iso="$ROOT/$OUTPUT_DIR/aether-${DISTRO_VERSION}-${ARCH}-dvd.iso"

rm -rf "$work"
mkdir -p "$iso_root/EFI/BOOT" "$iso_root/EFI/AETHER" "$iso_root/aether"

log "Staging ISO tree"
cp "$kernel_image" "$iso_root/$KERNEL_ESP_PATH"
cp "$ROOT/boot/grub/grub-dvd.cfg" "$iso_root/$GRUB_CFG_ESP_PATH"
cp "$ROOT/$OUTPUT_DIR/recovery.cpio.gz" "$iso_root/$RECOVERY_INITRAMFS"

"$ROOT/scripts/packages.sh" all >/dev/null
"$ROOT/scripts/packages.sh" verify >/dev/null
"$ROOT/scripts/packages.sh" stage "$iso_root/$PACKAGE_DVD_PATH" >/dev/null

{
    printf '%s %s (%s)\n' "$DISTRO_NAME" "$DISTRO_VERSION" "$ARCH"
    printf 'kernel: %s\n' "$(make -s -C "$ROOT/sources/linux-${KERNEL_VERSION}" kernelrelease)"
    printf 'built:  %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
} > "$iso_root/aether/version"

# GRUB EFI application with the embedded search/configfile stub.
read -r -a grub_modules <<< "$GRUB_MODULES"
"$grub_mkimage" --format x86_64-efi --output "$iso_root/$BOOTX64_PATH" \
    --prefix "$GRUB_PREFIX" --config "$ROOT/boot/grub/embed.cfg" "${grub_modules[@]}"

# El Torito needs a FAT image for the EFI boot entry.
truncate -s 8M "$esp_img"
mkfs.vfat -F 12 -n AETHER-ISO "$esp_img" >/dev/null
mmd -i "$esp_img" ::/EFI ::/EFI/BOOT
mcopy -i "$esp_img" "$iso_root/$BOOTX64_PATH" ::/EFI/BOOT/BOOTX64.EFI
cp "$esp_img" "$iso_root/EFI/BOOT/efiboot.img"

log "Writing ISO image"
xorriso -as mkisofs \
    -iso-level 3 -V AETHER_DVD -J -R \
    -eltorito-alt-boot -e EFI/BOOT/efiboot.img -no-emul-boot \
    -isohybrid-gpt-basdat \
    -o "$iso" "$iso_root" 2>&1 | tail -3

log "DVD ready: $iso ($(du -h "$iso" | cut -f1))"
