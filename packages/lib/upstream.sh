#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Shared helpers for recipes that build upstream source trees.
#
# The calling recipe must set:
#   dest     - DESTDIR staging directory
#   version  - component version
# and source scripts/lib/common.sh before this file.

: "${dest:?dest must be set before sourcing packages/lib/upstream.sh}"

# Pick the archive suffix from a URL.
archive_suffix() {
    case "$1" in
        *.tar.xz)  printf '.tar.xz' ;;
        *.tar.bz2) printf '.tar.bz2' ;;
        *.tar.gz)  printf '.tar.gz' ;;
        *.tgz)     printf '.tar.gz' ;;
        *)         printf '.tar.gz' ;;
    esac
}

# Download and extract one component. Sets SRC_DIR to the extracted tree.
# Usage: fetch_tarball URL NAME VERSION
fetch_tarball() {
    local url="$1" name="$2" ver="$3"
    local suffix archive
    suffix="$(archive_suffix "$url")"
    archive="$ROOT/bootstrap/downloads/${name}-${ver}${suffix}"
    mkdir -p "$(dirname "$archive")"
    if [[ ! -f "$archive" ]]; then
        log "Downloading $name $ver"
        wget -q -O "$archive" "$url"
    fi
    SRC_DIR="$ROOT/bootstrap/build/${name}-${ver}-src"
    rm -rf "$SRC_DIR"
    mkdir -p "$SRC_DIR"
    tar -xf "$archive" -C "$SRC_DIR" --strip-components=1
}

# Build with CMake and install into $dest.
# Usage: cmake_build SRC_DIR [extra cmake args...]
cmake_build() {
    local src="$1"; shift
    cmake -S "$src" -B "$src/build" \
        -DCMAKE_INSTALL_PREFIX=/usr \
        -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_TESTING=OFF \
        -DCMAKE_C_COMPILER="${CROSS_COMPILE:-}gcc" \
        -DCMAKE_CXX_COMPILER="${CROSS_COMPILE:-}g++" \
        "$@"
    cmake --build "$src/build" --parallel "${JOBS:-1}"
    DESTDIR="$dest" cmake --install "$src/build"
}

# Build with autotools and install into $dest.
# Usage: autotools_build SRC_DIR [extra configure args...]
autotools_build() {
    local src="$1"; shift
    ( cd "$src" && ./configure --prefix=/usr --host="${TARGET_TRIPLE}" "$@" )
    make -C "$src" -j"${JOBS:-1}"
    make -C "$src" DESTDIR="$dest" install
}

# Build with Meson/Ninja and install into $dest.
# Usage: meson_build SRC_DIR [extra meson args...]
meson_build() {
    local src="$1"; shift
    local args=(--prefix=/usr --buildtype=release)
    [[ -n "${MESON_CROSS_FILE:-}" ]] && args+=(--cross-file "$MESON_CROSS_FILE")
    meson setup "$src/build" "$src" "${args[@]}" "$@"
    ninja -C "$src/build"
    DESTDIR="$dest" ninja -C "$src/build" install
}
