#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# KDE Frameworks 6 - shared libraries used by Plasma and KDE applications.
# Requires Qt 6 (Core, Gui, Widgets, DBus, Network) in the target sysroot.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config
# shellcheck source=../lib/upstream.sh
source "$ROOT/packages/lib/upstream.sh"

version="${KDE_FRAMEWORKS_VERSION:-6.35.0}"
series="${version%.*}"
base="https://download.kde.org/stable/frameworks/${series}"

# Ordered so that each component's dependencies are already installed.
components=(
    extra-cmake-modules
    kcoreaddons kconfig ki18n kwidgetsaddons kjobwidgets
    kdbusaddons kguiaddons kiconthemes kitemviews kitemmodels
    karchive kcodecs kpackage kdeclarative kio solid sonnet
    ktextwidgets kcmutils kirigami
)

for component in "${components[@]}"; do
    fetch_tarball "${base}/${component}-${version}.tar.xz" "$component" "$version"
    log "Building KDE Frameworks component: $component"
    cmake_build "$SRC_DIR" -DKDE_INSTALL_USE_QT_SYS_PATHS=ON
done

log "KDE Frameworks $version installed into $dest"
