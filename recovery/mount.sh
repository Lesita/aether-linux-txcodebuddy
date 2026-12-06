#!/bin/sh
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Mount management for the installed Aether OS.
# Usage: mount.sh <mount|unmount|chroot>

. /recovery/lib.sh

MOUNT_POINT="/mnt/aether"
ROOT_LABEL="AETHER-ROOT"
ESP_LABEL="AETHER-EFI"

is_mounted() {
    mounted_at "$1"
}

mount_os() {
    mkdir -p "$MOUNT_POINT" 2>/dev/null
    if is_mounted "$MOUNT_POINT"; then
        printf 'Installed OS is already mounted at %s\n' "$MOUNT_POINT"
        return 0
    fi

    _root_dev=$(findfs "LABEL=$ROOT_LABEL" 2>/dev/null)
    if [ -z "$_root_dev" ]; then
        printf 'No filesystem labelled %s was found.\n' "$ROOT_LABEL"
        printf 'Check that the Aether root partition exists and is healthy.\n'
        return 1
    fi

    if mount -t ext4 "$_root_dev" "$MOUNT_POINT"; then
        printf 'Mounted %s (%s) at %s\n' "$_root_dev" "$ROOT_LABEL" "$MOUNT_POINT"
    else
        printf 'Failed to mount %s as ext4.\n' "$_root_dev"
        return 1
    fi

    mkdir -p "$MOUNT_POINT/boot/efi" 2>/dev/null
    _esp_dev=$(findfs "LABEL=$ESP_LABEL" 2>/dev/null)
    if [ -n "$_esp_dev" ]; then
        if mount -t vfat "$_esp_dev" "$MOUNT_POINT/boot/efi"; then
            printf 'Mounted %s (%s) at %s/boot/efi\n' "$_esp_dev" "$ESP_LABEL" "$MOUNT_POINT"
        else
            printf 'Root mounted, but the EFI System Partition could not be mounted.\n'
        fi
    else
        printf 'No filesystem labelled %s found; root only.\n' "$ESP_LABEL"
    fi

    section "Top level of installed OS"
    ls -l "$MOUNT_POINT" 2>/dev/null | head -30
}

unmount_os() {
    if ! is_mounted "$MOUNT_POINT"; then
        printf 'Nothing is mounted at %s\n' "$MOUNT_POINT"
        return 0
    fi
    umount "$MOUNT_POINT/boot/efi" 2>/dev/null || true
    if umount "$MOUNT_POINT"; then
        printf 'Unmounted %s\n' "$MOUNT_POINT"
    else
        printf 'Could not unmount %s (is it busy?)\n' "$MOUNT_POINT"
        return 1
    fi
}

chroot_os() {
    if ! is_mounted "$MOUNT_POINT"; then
        printf 'Mount the installed OS first (option 2).\n'
        return 1
    fi
    if [ ! -x "$MOUNT_POINT/bin/sh" ]; then
        printf 'No /bin/sh found in the installed OS; cannot chroot.\n'
        return 1
    fi

    mkdir -p "$MOUNT_POINT/proc" "$MOUNT_POINT/sys" "$MOUNT_POINT/dev" 2>/dev/null
    mount -t proc proc "$MOUNT_POINT/proc" 2>/dev/null
    mount -t sysfs sysfs "$MOUNT_POINT/sys" 2>/dev/null
    mount -o bind /dev "$MOUNT_POINT/dev" 2>/dev/null

    printf 'Entering installed OS shell. Type "exit" to return to recovery.\n'
    chroot "$MOUNT_POINT" /bin/sh

    umount "$MOUNT_POINT/proc" 2>/dev/null || true
    umount "$MOUNT_POINT/sys" 2>/dev/null || true
    umount "$MOUNT_POINT/dev" 2>/dev/null || true
}

case "${1:-mount}" in
    mount)   mount_os ;;
    unmount) unmount_os ;;
    chroot)  chroot_os ;;
    *)
        printf 'Usage: %s <mount|unmount|chroot>\n' "$0"
        exit 1
        ;;
esac
