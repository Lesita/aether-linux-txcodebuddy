#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# KDE Gear applications: file manager, terminal, editor, archiver, screenshot,
# image viewer and document viewer.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config
# shellcheck source=../lib/upstream.sh
source "$ROOT/packages/lib/upstream.sh"

version="${KDE_GEAR_VERSION:-26.12.0}"
base="https://download.kde.org/stable/release-service/${version}/src"

components=(
    dolphin konsole kate ark spectacle gwenview okular
)

for component in "${components[@]}"; do
    fetch_tarball "${base}/${component}-${version}.tar.xz" "$component" "$version"
    log "Building KDE Gear component: $component"
    cmake_build "$SRC_DIR"
done

log "KDE Gear $version installed into $dest"
