#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# KDE Plasma 6 desktop workspace, window manager and system settings.
# Requires KDE Frameworks and Qt 6 from the target sysroot.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config
# shellcheck source=../lib/upstream.sh
source "$ROOT/packages/lib/upstream.sh"

version="${KDE_PLASMA_VERSION:-6.8.0}"
base="https://download.kde.org/stable/plasma/${version}"

# Ordered so that each component's dependencies are already installed.
components=(
    libplasma kscreen kwin
    plasma-workspace plasma-desktop
    plasma-pa plasma-nm powerdevil systemsettings breeze
)

for component in "${components[@]}"; do
    fetch_tarball "${base}/${component}-${version}.tar.xz" "$component" "$version"
    log "Building Plasma component: $component"
    case "$component" in
        kwin) cmake_build "$SRC_DIR" -DKWIN_BUILD_X11=ON ;;
        *)    cmake_build "$SRC_DIR" ;;
    esac
done

log "KDE Plasma $version installed into $dest"
