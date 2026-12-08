#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Build Dropbear SSH into a package staging directory.
# Referenced by config/packages.conf as a "provisioned" package.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config

version="${DROPBEAR_VERSION:-2024.86}"
url="${PACKAGE_URL:-${DROPBEAR_URL:-https://dropbear.nl/mirror/releases/dropbear-${version}.tar.bz2}}"
tarball="$ROOT/bootstrap/downloads/dropbear-${version}.tar.bz2"
build_dir="$ROOT/bootstrap/build/dropbear-${version}-src"
# DESTDIR is set by scripts/packages.sh when producing a package archive.
dest="${DESTDIR:-$ROOT/rootfs}"

mkdir -p "$(dirname "$tarball")" "$ROOT/bootstrap/build"
if [[ ! -f "$tarball" ]]; then
    log "Downloading dropbear $version"
    wget -q -O "$tarball" "$url"
fi

rm -rf "$build_dir"
mkdir -p "$build_dir"
tar -xf "$tarball" -C "$build_dir" --strip-components=1

toolchain="$ROOT/bootstrap/toolchain/musl/bin/musl-gcc"
[[ -x "$toolchain" ]] || die "musl toolchain missing: $toolchain (run 'make bootstrap' first)"
log "Building dropbear $version for $TARGET_ARCH (static, musl)"
cd "$build_dir"
./configure --prefix=/usr --disable-zlib --enable-static --disable-lastlog \
    --disable-utmp --disable-utmpx --disable-wtmp --disable-wtmpx \
    CC="$toolchain"
make -j"${JOBS:-$(nproc)}" PROGRAMS="dropbear dbclient dropbearkey dropbearconvert scp"
mkdir -p "$dest"
make DESTDIR="$dest" install

log "dropbear installed into $dest"
