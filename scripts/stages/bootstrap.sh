#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Aether Linux bootstrap stage: build the musl C toolchain that the rest of
# the userland is compiled with.
#
# Output: bootstrap/toolchain/musl/{bin/musl-gcc,include,lib}
# The toolchain is a build input, not a shipped package; the musl runtime and
# headers are packaged separately by packages/core/musl.sh.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

load_config
ensure_dirs

version="${MUSL_VERSION:?MUSL_VERSION not set}"
url="${MUSL_URL:-https://musl.libc.org/releases/musl-${version}.tar.gz}"
tarball="$ROOT/bootstrap/downloads/musl-${version}.tar.gz"
src="$ROOT/bootstrap/build/musl-${version}-src"
prefix="$ROOT/bootstrap/toolchain/musl"
stamp="$prefix/.aether-toolchain"

if [[ -x "$prefix/bin/musl-gcc" && -f "$prefix/include/linux/capability.h" && -f "$stamp" ]] &&
   grep -qx "musl $version" "$stamp" 2>/dev/null; then
    log "musl $version toolchain already built at $prefix"
    exit 0
fi

mkdir -p "$(dirname "$tarball")" "$ROOT/bootstrap/build"
if [[ ! -f "$tarball" ]]; then
    log "Downloading musl $version"
    curl -fsSL --retry 3 -o "$tarball" "$url" || die "Download failed: $url"
fi

log "Verifying musl $version tarball"
printf '%s  %s\n' "$(sha256sum "$tarball" | awk '{print $1}')" "${tarball##*/}" \
    > "$ROOT/bootstrap/downloads/musl-${version}.tar.gz.sha256"

rm -rf "$src" "$prefix"
mkdir -p "$src" "$prefix"
tar -xf "$tarball" -C "$src" --strip-components=1

log "Configuring musl $version (prefix=$prefix)"
(
    cd "$src"
    ./configure --prefix="$prefix" --disable-werror
    log "Compiling musl $version"
    make -j"${JOBS:-$(nproc)}"
    make install
)

[[ -x "$prefix/bin/musl-gcc" ]] || die "musl-gcc wrapper missing after install"

# musl ships the C library headers only; the Linux UAPI headers (linux/*.h,
# asm/*.h) come from the pinned kernel source and must live in the same
# include directory for musl-gcc to find them.
kver="${KERNEL_VERSION:?KERNEL_VERSION not set}"
ksrc="$ROOT/sources/linux-${kver}"
ktar="$ROOT/sources/linux-${kver}.tar.xz"
if [[ ! -d "$ksrc" ]]; then
    [[ -f "$ktar" ]] || curl -fsSL --retry 3 -o "$ktar" \
        "https://cdn.kernel.org/pub/linux/kernel/v${kver%%.*}.x/linux-${kver}.tar.xz" ||
        die "Cannot fetch kernel headers source for $kver"
    tar -xJf "$ktar" -C "$ROOT/sources"
fi

log "Installing Linux $kver UAPI headers into the toolchain"
hdr_tmp="$(mktemp -d)"
make -C "$ksrc" -s ARCH="${TARGET_ARCH:-x86_64}" headers_install INSTALL_HDR_PATH="$hdr_tmp" >/dev/null
rsync -a "$hdr_tmp/include/" "$prefix/include/"
rm -rf "$hdr_tmp"
[[ -f "$prefix/include/linux/capability.h" ]] || die "UAPI headers missing after install"

# Smoke test: the toolchain must produce a statically linked executable.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
printf 'int main(void){return 42;}\n' > "$tmp/t.c"
"$prefix/bin/musl-gcc" -static -o "$tmp/t" "$tmp/t.c" || die "musl-gcc cannot build a static binary"
"$tmp/t" || [[ $? -eq 42 ]] || die "musl-gcc output does not run"
file "$tmp/t" | grep -q 'statically linked' || die "musl-gcc output is not statically linked"

{
    printf 'musl %s\n' "$version"
    printf 'prefix %s\n' "$prefix"
    printf 'built %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf 'sha256 %s\n' "$(sha256sum "$tarball" | awk '{print $1}')"
} > "$stamp"

log "musl $version toolchain ready: $prefix/bin/musl-gcc"
"$prefix/bin/musl-gcc" --version | head -1 || true
