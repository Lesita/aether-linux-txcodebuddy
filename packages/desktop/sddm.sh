#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# SDDM display manager and login screen used by the KDE Plasma session.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config
# shellcheck source=../lib/upstream.sh
source "$ROOT/packages/lib/upstream.sh"

version="${SDDM_VERSION:-0.21.0}"
url="https://github.com/sddm/sddm/releases/download/v${version}/sddm-${version}.tar.xz"

fetch_tarball "$url" sddm "$version"
log "Building SDDM $version"
cmake_build "$SRC_DIR" \
    -DBUILD_MAN_PAGES=OFF \
    -DSDDM_NO_SYSTEMD=OFF \
    -DUSE_QT6=ON

log "SDDM $version installed into $dest"
