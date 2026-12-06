#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Build a static busybox userland into the staging rootfs.
# Recipe referenced by config/packages.conf.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config

version="${BUSYBOX_VERSION:-1.36.1}"
url="${PACKAGE_URL:-${BUSYBOX_URL:-https://busybox.net/downloads/busybox-${version}.tar.bz2}}"
tarball="$ROOT/bootstrap/downloads/busybox-${version}.tar.bz2"
build_dir="$ROOT/bootstrap/build/busybox-${version}-src"
# DESTDIR is set by scripts/packages.sh when producing a package archive.
dest="${DESTDIR:-$ROOT/rootfs}"

mkdir -p "$(dirname "$tarball")" "$ROOT/bootstrap/build"
if [[ ! -f "$tarball" ]]; then
    log "Downloading busybox $version"
    wget -q -O "$tarball" "$url"
fi

rm -rf "$build_dir"
mkdir -p "$build_dir"
tar -xf "$tarball" -C "$build_dir" --strip-components=1

log "Configuring busybox $version (static, ash, getty)"
cd "$build_dir"
make defconfig >/dev/null
sed -i \
    -e 's/^# CONFIG_STATIC is not set/CONFIG_STATIC=y/' \
    -e 's/^# CONFIG_ASH is not set/CONFIG_ASH=y/' \
    -e 's/^# CONFIG_SH_IS_ASH is not set/CONFIG_SH_IS_ASH=y/' \
    -e 's/^# CONFIG_GETTY is not set/CONFIG_GETTY=y/' \
    -e 's/^# CONFIG_HOSTNAME is not set/CONFIG_HOSTNAME=y/' \
    .config

make -j"${JOBS:-1}" CROSS_COMPILE="${CROSS_COMPILE:-${TARGET_TRIPLE}-}"
make CONFIG_PREFIX="$dest" install

if [[ -z "${DESTDIR:-}" ]]; then
    # rootfs/init is tracked in the repository; ensure it stays executable.
    chmod +x "$ROOT/rootfs/init"
fi

log "busybox and applet links installed into $dest"
