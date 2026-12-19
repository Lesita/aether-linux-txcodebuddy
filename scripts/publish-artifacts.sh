#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Copy the build outputs into artifacts/, the tree that is committed to Git.
#
# The installation ISO is part of the distribution and fits inside GitHub's
# per-file limit, so it is committed here alongside the kernel, userland and
# package pool. Only the 512 MiB disk image is too large for a Git repository;
# it is published as a release asset instead.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

load_config

arch="${TARGET_ARCH:-x86_64}"
out="$ROOT/$OUTPUT_DIR/$arch"
art="$ROOT/artifacts"
release="$(cat "$out/kernel-build.txt" 2>/dev/null | awk -F= '/^kernel_release=/{print $2}')"
[[ -n "$release" ]] || die "Kernel build info missing: $out/kernel-build.txt (run 'make kernel')"

kdir="$art/kernel/$release"
udir="$art/userland/$arch"
idir="$art/initramfs/$arch"
pdir="$art/packages/$arch"
mdir="$art/iso/$arch"

rm -rf "$art/kernel" "$art/userland" "$art/initramfs" "$art/packages" "$art/iso"
mkdir -p "$kdir" "$udir" "$idir" "$pdir" "$mdir"

log "Staging kernel $release"
cp "$out/bzImage" "$kdir/bzImage"
xz -9 -T0 -c "$out/System.map" > "$kdir/System.map.xz"
cp "$out/config-$release" "$kdir/config-$release"
cp "$out/modules-$release.tar.zst" "$kdir/modules-$release.tar.zst"
cp "$out/kernel-build.txt" "$kdir/kernel-build.txt"

log "Staging userland"
cp "$ROOT/rootfs/bin/busybox" "$udir/busybox-${BUSYBOX_VERSION}-static"
cp "$ROOT/rootfs/usr/sbin/dropbear" "$udir/dropbear-${DROPBEAR_VERSION:-2024.86}-static" 2>/dev/null || \
    warn "dropbear binary not found in rootfs; skipped"

log "Staging recovery initramfs"
cp "$ROOT/$OUTPUT_DIR/recovery.cpio.gz" "$idir/recovery.cpio.gz"

log "Staging package pool"
cp "$ROOT/$OUTPUT_DIR/packages/manifest.txt" "$pdir/manifest.txt"
mkdir -p "$pdir/pool"
cp "$ROOT/$OUTPUT_DIR/packages/pool/"*.tar.gz "$pdir/pool/"

log "Staging installation ISO"
iso="$ROOT/$OUTPUT_DIR/aether-${DISTRO_VERSION}-${arch}-dvd.iso"
[[ -f "$iso" ]] || die "Installation ISO not found: $iso (run 'make dvd')"
cp "$iso" "$mdir/aether-${DISTRO_VERSION}-${arch}-dvd.iso"

log "Writing checksums"
(
    cd "$art"
    find . -type f ! -name SHA256SUMS ! -name INVENTORY.txt -printf '%P\n' | sort |
        while read -r f; do printf '%s  %s\n' "$(sha256sum "$f" | awk '{print $1}')" "$f"; done \
        > SHA256SUMS
)

{
    printf 'Aether Linux %s artifacts (%s)\n' "$DISTRO_VERSION" "$arch"
    printf 'generated: %s\n\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf '%-58s %10s\n' FILE BYTES
    (
        cd "$art"
        find . -type f ! -name INVENTORY.txt -printf '%P\n' | sort | while read -r f; do
            printf '%-58s %10s\n' "$f" "$(stat -c %s "$f")"
        done
    )
} > "$art/INVENTORY.txt"

log "Artifacts staged in $art ($(du -sh "$art" | cut -f1))"
cat "$art/INVENTORY.txt"
