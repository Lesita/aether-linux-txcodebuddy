#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Smart card toolkit: pcsc-lite daemon, CCID reader driver and OpenSC tools.
#
# Provides pcscd, pkcs15-tool, pkcs11-tool, opensc-tool and card reader support
# for PIV, CAC, eID and PKCS#15 cards.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config
# shellcheck source=../lib/upstream.sh
source "$ROOT/packages/lib/upstream.sh"

pcsc_version="${PCSCLITE_VERSION:-2.3.1}"
ccid_version="${CCID_VERSION:-1.6.1}"
opensc_version="${OPENSC_VERSION:-0.26.1}"

log "Building pcsc-lite $pcsc_version"
fetch_tarball "https://pcsclite.apdu.fr/files/pcsc-lite-${pcsc_version}.tar.bz2" pcsc-lite "$pcsc_version"
autotools_build "$SRC_DIR" \
    --disable-libsystemd \
    --disable-polkit \
    --enable-usbdropdir=/usr/lib/pcsc/drivers

log "Building CCID $ccid_version"
fetch_tarball "https://pcsclite.apdu.fr/files/ccid-${ccid_version}.tar.bz2" ccid "$ccid_version"
autotools_build "$SRC_DIR" --enable-usbdropdir=/usr/lib/pcsc/drivers

log "Building OpenSC $opensc_version"
fetch_tarball "https://github.com/OpenSC/OpenSC/releases/download/${opensc_version}/opensc-${opensc_version}.tar.gz" opensc "$opensc_version"
autotools_build "$SRC_DIR" --disable-doc --disable-tests --disable-sm

log "Smart card toolkit installed into $dest"
