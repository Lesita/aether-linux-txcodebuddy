#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Endpoint management toolkit: osquery and the Fleet MDM agent (fleetd).
#
# osquery exposes the device state as SQL tables; fleetd enrols the host with a
# Fleet server for policy, query and software inventory.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config
# shellcheck source=../lib/upstream.sh
source "$ROOT/packages/lib/upstream.sh"

osquery_version="${OSQUERY_VERSION:-5.15.0}"
fleet_version="${FLEET_VERSION:-4.60.0}"

log "Building osquery $osquery_version"
fetch_tarball "https://github.com/osquery/osquery/archive/refs/tags/${osquery_version}.tar.gz" osquery "$osquery_version"
cmake_build "$SRC_DIR" -DOSQUERY_BUILD_TESTS=OFF -DOSQUERY_BUILD_SDK=OFF

log "Building fleetd $fleet_version"
fetch_tarball "https://github.com/fleetdm/fleet/archive/refs/tags/v${fleet_version}.tar.gz" fleet "$fleet_version"
mkdir -p "$dest/usr/bin"
( cd "$SRC_DIR" && \
  GOOS=linux GOARCH=amd64 CGO_ENABLED=0 \
  go build -trimpath -ldflags="-s -w" -o "$dest/usr/bin/fleetd" ./cmd/fleetd )

log "Endpoint management toolkit installed into $dest"
