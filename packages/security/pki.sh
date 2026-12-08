#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# PKI toolkit: OpenSSL, GnuTLS and p11-kit.
#
# Provides CA creation, certificate issuance, TLS testing, PKCS#12 handling and
# PKCS#11 module discovery for smart cards and HSMs.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config
# shellcheck source=../lib/upstream.sh
source "$ROOT/packages/lib/upstream.sh"

openssl_version="${OPENSSL_VERSION:-3.5.4}"
gnutls_version="${GNUTLS_VERSION:-3.8.9}"
p11kit_version="${P11KIT_VERSION:-0.25.5}"

log "Building OpenSSL $openssl_version"
fetch_tarball "https://www.openssl.org/source/openssl-${openssl_version}.tar.gz" openssl "$openssl_version"
( cd "$SRC_DIR" && ./Configure --prefix=/usr --openssldir=/etc/ssl \
    --libdir=lib linux-x86_64 shared )
make -C "$SRC_DIR" -j"${JOBS:-1}"
make -C "$SRC_DIR" DESTDIR="$dest" install_sw install_ssldirs

log "Building GnuTLS $gnutls_version"
fetch_tarball "https://www.gnupg.org/ftp/gcrypt/gnutls/v3.8/gnutls-${gnutls_version}.tar.xz" gnutls "$gnutls_version"
autotools_build "$SRC_DIR" --disable-doc --disable-guile --disable-tests

log "Building p11-kit $p11kit_version"
fetch_tarball "https://github.com/p11-glue/p11-kit/releases/download/${p11kit_version}/p11-kit-${p11kit_version}.tar.xz" p11-kit "$p11kit_version"
meson_build "$SRC_DIR" -Dtrust_paths=/etc/pki/ca-trust/source

log "PKI toolkit installed into $dest"
