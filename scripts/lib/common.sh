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
}

ensure_dirs() {
    mkdir -p "$ROOT/$OUTPUT_DIR" \
             "$ROOT/rootfs" \
             "$ROOT/kernel" \
             "$ROOT/bootstrap"
}

not_implemented() {
    warn "Stage '$1' is a placeholder and is not implemented yet (Phase 0)."
}
