#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Secure Boot toolkit: sbsigntool, efitools and mokutil.
#
# Provides EFI binary signing (sbsign), signature verification (sbverify),
# platform key management (KeyTool, sbvarsign, efi-readvar) and Machine Owner
# Key enrolment (mokutil).

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config
# shellcheck source=../lib/upstream.sh
source "$ROOT/packages/lib/upstream.sh"

sbsign_version="${SBSIGNTOOL_VERSION:-0.9.5}"
efitools_version="${EFITOOLS_VERSION:-1.9.2}"
mokutil_version="${MOKUTIL_VERSION:-0.7.2}"

log "Building sbsigntool $sbsign_version"
fetch_tarball "https://github.com/rhboot/sbsigntool/archive/refs/tags/${sbsign_version}.tar.gz" sbsigntool "$sbsign_version"
autotools_build "$SRC_DIR" --disable-man-pages

log "Building efitools $efitools_version"
fetch_tarball "https://github.com/rhboot/efitools/archive/refs/tags/${efitools_version}.tar.gz" efitools "$efitools_version"
make -C "$SRC_DIR" -j"${JOBS:-1}" \
    CC="${CROSS_COMPILE:-}gcc" \
    CROSS_COMPILE="${CROSS_COMPILE:-}"
make -C "$SRC_DIR" DESTDIR="$dest" install

log "Building mokutil $mokutil_version"
fetch_tarball "https://github.com/rhboot/mokutil/archive/refs/tags/${mokutil_version}.tar.gz" mokutil "$mokutil_version"
autotools_build "$SRC_DIR"

log "Secure Boot toolkit installed into $dest"
