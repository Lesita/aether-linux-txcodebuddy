#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Shared shell helpers for the Aether Linux build.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
CONFIG="${CONFIG:-$ROOT/config/build.conf}"

log()  { printf '\033[1;36m[aether]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31m[error]\033[0m %s\n' "$*" >&2; exit 1; }

load_config() {
    [[ -f "$CONFIG" ]] || die "Missing configuration: $CONFIG"
    # shellcheck disable=SC1090
    source "$CONFIG"
    : "${DISTRO_NAME:?DISTRO_NAME not set}"
    : "${TARGET_ARCH:?TARGET_ARCH not set}"
    : "${OUTPUT_DIR:?OUTPUT_DIR not set}"
    # Exported so kconfig-generated timestamps (BusyBox's banner, for one) and
    # archive mtimes are fixed for a given source tree.
    : "${SOURCE_DATE_EPOCH:=1700000000}"
    export SOURCE_DATE_EPOCH
}

ensure_dirs() {
    mkdir -p "$ROOT/$OUTPUT_DIR" \
             "$ROOT/rootfs" \
             "$ROOT/kernel" \
             "$ROOT/bootstrap"
}

# Path of a vendored upstream tarball. The build never downloads sources:
# everything it compiles is committed under sources/upstream/.
source_tarball() {
    local name="$1" path="$ROOT/sources/upstream/$1"
    [[ -f "$path" ]] || die "Vendored source missing: sources/upstream/$name"
    printf '%s\n' "$path"
}

# Verify a vendored tarball against sources/SHA256SUMS.
verify_vendored() {
    local file="$1" name sums expected actual
    name="${file##*/}"
    sums="$ROOT/sources/SHA256SUMS"
    [[ -f "$sums" ]] || die "Missing sources/SHA256SUMS"
    expected="$(awk -v n="$name" '$2 == n {print $1}' "$sums")"
    [[ -n "$expected" ]] || die "sources/SHA256SUMS has no entry for $name"
    actual="$(sha256sum "$file" | awk '{print $1}')"
    [[ "$expected" == "$actual" ]] ||
        die "Checksum mismatch for $name (expected $expected, got $actual)"
    log "Checksum verified: $name ${actual:0:16}..."
}

not_implemented() {
    warn "Stage '$1' is a placeholder and is not implemented yet (Phase 0)."
}
