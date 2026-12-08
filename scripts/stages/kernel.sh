#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Aether Linux kernel stage: fetch, verify, configure, compile and stage the
# Linux kernel that ships with the distribution.
#
# Output (under output/<arch>/):
#   bzImage                    bootable kernel image
#   System.map                 symbol table for the shipped image
#   config-<release>           resolved configuration actually used
#   modules-<release>.tar.zst  loadable modules + modules.dep
#   kernel-build.txt           provenance: version, sha256, compiler, sizes

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

load_config
ensure_dirs

arch="${TARGET_ARCH:-x86_64}"
version="${KERNEL_VERSION:?KERNEL_VERSION not set}"
base_url="${KERNEL_URL:-https://cdn.kernel.org/pub/linux/kernel/v${version%%.*}.x}"
jobs="${JOBS:-$(nproc)}"

tarball="$ROOT/sources/linux-${version}.tar.xz"
src="$ROOT/sources/linux-${version}"
out="$ROOT/$OUTPUT_DIR/$arch"
fragment="$ROOT/config/kernel/x86_64_efi_defconfig"
lean="$ROOT/config/kernel/x86_64_efi_lean.fragment"

mkdir -p "$ROOT/sources" "$out"

if [[ ! -f "$tarball" ]]; then
    log "Downloading Linux $version from $base_url"
    curl -fsSL --retry 3 -o "$tarball" "$base_url/linux-${version}.tar.xz" ||
        die "Download failed: $base_url/linux-${version}.tar.xz"
    curl -fsSL --retry 3 -o "$ROOT/sources/sha256sums.asc" "$base_url/sha256sums.asc" ||
        warn "Could not fetch upstream checksum list"
fi

# Verify against the checksum list published by kernel.org.
sums="$ROOT/sources/sha256sums.asc"
if [[ -f "$sums" ]]; then
    expected="$(awk -v f="linux-${version}.tar.xz" '$2 == f {print $1}' "$sums")"
    actual="$(sha256sum "$tarball" | awk '{print $1}')"
    if [[ -n "$expected" ]]; then
        [[ "$expected" == "$actual" ]] ||
            die "Checksum mismatch for linux-${version}.tar.xz (expected $expected, got $actual)"
        log "Checksum verified: ${actual:0:16}..."
    else
        warn "linux-${version}.tar.xz not listed in upstream checksum file"
    fi
else
    warn "No upstream checksum file available; recording local digest only"
fi

if [[ ! -d "$src" ]]; then
    log "Extracting linux-${version}.tar.xz"
    tar -xJf "$tarball" -C "$ROOT/sources"
fi

log "Configuring Linux $version for $arch"
# Only seed from the upstream defconfig on a fresh tree: re-running it would
# clobber a configured tree and force a full rebuild every time.
if [[ ! -f "$src/.config" ]]; then
    make -C "$src" -s ARCH="$arch" x86_64_defconfig
fi
"$src/scripts/kconfig/merge_config.sh" -m -O "$src" "$src/.config" "$fragment" >/dev/null
"$src/scripts/kconfig/merge_config.sh" -m -O "$src" "$src/.config" "$lean" >/dev/null
# Distribution identity in `uname -r`, and no git-describe suffix so the
# release name is stable across build hosts.
"$src/scripts/config" --file "$src/.config" \
    --set-str LOCALVERSION "-aether" --disable LOCALVERSION_AUTO \
    --disable DEBUG_INFO_BTF
make -C "$src" -s ARCH="$arch" olddefconfig

release="$(make -C "$src" -s ARCH="$arch" kernelrelease)"
log "Kernel release: $release"

log "Compiling bzImage and modules (-j$jobs)"
make -C "$src" -j"$jobs" ARCH="$arch" bzImage modules 2>&1 | tail -5

[[ -f "$src/arch/$arch/boot/bzImage" ]] || die "bzImage was not produced"

log "Staging artifacts into $out"
cp -f "$src/arch/$arch/boot/bzImage" "$out/bzImage"
cp -f "$src/System.map" "$out/System.map"
cp -f "$src/.config" "$out/config-$release"

modstage="$(mktemp -d)"
trap 'rm -rf "$modstage"' EXIT
make -C "$src" -s ARCH="$arch" modules_install INSTALL_MOD_PATH="$modstage" \
    INSTALL_MOD_STRIP=1 >/dev/null
# Drop the build/source symlinks: they point at transient paths.
rm -f "$modstage/lib/modules/$release/build" "$modstage/lib/modules/$release/source"
if [[ -d "$modstage/lib/modules/$release" ]]; then
    tar -C "$modstage/lib/modules" -I 'zstd -19 -T0' -cf "$out/modules-$release.tar.zst" "$release"
fi

{
    printf 'kernel_version=%s\n' "$version"
    printf 'kernel_release=%s\n' "$release"
    printf 'arch=%s\n' "$arch"
    printf 'tarball_sha256=%s\n' "$(sha256sum "$tarball" | awk '{print $1}')"
    printf 'compiler=%s\n' "$(gcc --version | head -1)"
    printf 'built=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf 'bzImage_bytes=%s\n' "$(stat -c %s "$out/bzImage")"
    printf 'modules_bytes=%s\n' "$(stat -c %s "$out/modules-$release.tar.zst" 2>/dev/null || echo 0)"
    printf 'module_count=%s\n' "$(find "$modstage/lib/modules/$release" -name '*.ko*' 2>/dev/null | wc -l)"
} > "$out/kernel-build.txt"

log "bzImage:  $(du -h "$out/bzImage" | cut -f1)"
log "modules:  $(du -h "$out/modules-$release.tar.zst" | cut -f1)"
log "Kernel stage complete"
