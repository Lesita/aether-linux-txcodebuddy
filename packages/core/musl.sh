#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Build musl libc into the staging rootfs.
# Recipe referenced by config/packages.conf.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config

version="${MUSL_VERSION:-1.2.4}"
url="${PACKAGE_URL:-${MUSL_URL:-https://musl.libc.org/releases/musl-${version}.tar.gz}}"
tarball="$ROOT/bootstrap/downloads/musl-${version}.tar.gz"
build_dir="$ROOT/bootstrap/build/musl-${version}-src"
# DESTDIR is set by scripts/packages.sh when producing a package archive.
# Without it, install straight into the staging rootfs (legacy build path).
dest="${DESTDIR:-$ROOT/rootfs}"

mkdir -p "$(dirname "$tarball")" "$ROOT/bootstrap/build"
if [[ ! -f "$tarball" ]]; then
    log "Downloading musl $version"
    wget -q -O "$tarball" "$url"
fi

rm -rf "$build_dir"
mkdir -p "$build_dir"
tar -xf "$tarball" -C "$build_dir" --strip-components=1

# Build with the host compiler: the package ships the musl runtime and
# headers for $TARGET_ARCH, which is the host architecture during a native
# build. A cross build would set CC to ${TARGET_TRIPLE}-gcc here instead.
log "Building musl $version for $TARGET_ARCH"
cd "$build_dir"
./configure --prefix=/usr --disable-werror
make -j"${JOBS:-$(nproc)}"
make DESTDIR="$dest" install

# The musl-gcc wrapper is a build tool, not part of the shipped runtime.
rm -f "$dest/usr/bin/musl-gcc"
rmdir "$dest/usr/bin" 2>/dev/null || true

log "musl installed into $dest"
