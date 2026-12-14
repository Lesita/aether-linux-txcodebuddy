#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Build-time package pipeline for Aether Linux.
#
# Turns config/packages.conf into:
#   output/packages/pool/<name>-<version>.tar.gz   package archives (the "DVD")
#   output/packages/manifest.txt                   name|version|type|locked|archive|sha256|installed
#
# It also installs provisioned and persistent packages into the staging rootfs.
# Included packages are deliberately never installed here.
#
# Usage: scripts/packages.sh <build|install|manifest|stage DIR|verify|list|all>

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

load_config

PACKAGES_CONF="${PACKAGES_CONF:-$ROOT/config/packages.conf}"
PKG_OUT="${PACKAGE_OUT:-$ROOT/$OUTPUT_DIR/packages}"
POOL_DIR="$PKG_OUT/pool"
MANIFEST="$PKG_OUT/manifest.txt"
ROOTFS_DIR="${ROOTFS_DIR:-$ROOT/rootfs}"
PACKAGE_STAGE_ROOT="${PACKAGE_STAGE_ROOT:-$ROOT/bootstrap/build/packages}"
VALID_TYPES=" included provisioned persistent "

[[ -f "$PACKAGES_CONF" ]] || die "Missing package list: $PACKAGES_CONF"

package_names() {
    awk -F'|' '/^[[:space:]]*#/ {next} NF >= 5 {print $1}' "$PACKAGES_CONF"
}

package_field() {
    # $1 = name, $2 = field number (1-based in the conf, plus trailing fields)
    awk -F'|' -v n="$1" -v f="$2" \
        '/^[[:space:]]*#/ {next} $1 == n {print $f; exit}' "$PACKAGES_CONF"
}

archive_for() {
    printf '%s/%s-%s.tar.gz' "$POOL_DIR" "$1" "$(package_field "$1" 2)"
}

validate_conf() {
    local name version type recipe seen=" "
    while IFS='|' read -r name version type _url recipe || [[ -n "$name" ]]; do
        [[ -z "$name" || "$name" =~ ^[[:space:]]*# ]] && continue
        [[ -n "$version" && -n "$type" && -n "$recipe" ]] ||
            die "Malformed package line for '$name' in $PACKAGES_CONF"
        [[ "$VALID_TYPES" == *" $type "* ]] ||
            die "Unknown package type '$type' for '$name' (expected included|provisioned|persistent)"
        [[ "$seen" != *" $name "* ]] || die "Duplicate package name: $name"
        seen="$seen$name "
    done < "$PACKAGES_CONF"
}

build_one() {
    local name="$1" version type url recipe stage archive
    version="$(package_field "$name" 2)"
    type="$(package_field "$name" 3)"
    url="$(package_field "$name" 4)"
    recipe="$(package_field "$name" 5)"
    stage="$PACKAGE_STAGE_ROOT/$name-$version/destdir"
    archive="$(archive_for "$name")"

    mkdir -p "$POOL_DIR" "$stage"
    if [[ -f "$archive" ]]; then
        log "Package $name-$version already archived, skipping build"
        return
    fi

    if [[ -z "$(find "$stage" -mindepth 1 -print -quit 2>/dev/null)" ]]; then
        [[ -f "$ROOT/$recipe" ]] || die "Recipe not found for $name: $recipe"
        log "Building $name-$version ($type)"
        DESTDIR="$stage" PACKAGE_URL="$url" bash "$ROOT/$recipe"
    else
        log "Using pre-staged tree for $name-$version"
    fi
    [[ -n "$(find "$stage" -mindepth 1 -print -quit 2>/dev/null)" ]] ||
        die "Recipe for $name produced an empty package"

    # Deterministic archive: sorted members, fixed mtime/owner, no gzip timestamp.
    tar --sort=name --mtime="@${SOURCE_DATE_EPOCH:-1700000000}" \
        --owner=0 --group=0 --numeric-owner -C "$stage" -cf - . |
        gzip -n -9 > "$archive"
    log "Archived $name-$version ($type)"
}

build_all() {
    validate_conf
    local name
    while read -r name; do
        build_one "$name"
    done < <(package_names)
}

install_one() {
    local name="$1" root="$2" version type archive marker_dir
    version="$(package_field "$name" 2)"
    type="$(package_field "$name" 3)"
    archive="$(archive_for "$name")"
    [[ -f "$archive" ]] || die "Archive missing for $name: $archive (run 'build' first)"
    [[ "$type" == "included" ]] &&
        die "Refusing to pre-install included package '$name' into the OS image"

    marker_dir="$root/var/lib/aether/packages"
    mkdir -p "$root" "$marker_dir"
    rm -f "$marker_dir/$name-"*.installed
    tar -xzf "$archive" -C "$root"
    cat > "$marker_dir/$name-$version.installed" <<EOF
name='$name'
version='$version'
type='$type'
installed='yes'
EOF
    log "Installed $name-$version ($type) into $root"
}

install_all() {
    validate_conf
    local name type
    while read -r name; do
        type="$(package_field "$name" 3)"
        case "$type" in
            provisioned|persistent) install_one "$name" "$ROOTFS_DIR" ;;
            included) log "Skipping $name (included: DVD only)" ;;
        esac
    done < <(package_names)
}

write_manifest() {
    validate_conf
    local name version type locked archive installed sum
    mkdir -p "$PKG_OUT"
    {
        printf '# Aether Linux package manifest (generated; do not edit)\n'
        printf '# name|version|type|locked|archive|sha256|installed\n'
    } > "$MANIFEST"
    while read -r name; do
        version="$(package_field "$name" 2)"
        type="$(package_field "$name" 3)"
        archive="$(archive_for "$name")"
        [[ -f "$archive" ]] || die "Archive missing for $name: $archive (run 'build' first)"
        sum="$(sha256sum "$archive" | awk '{print $1}')"
        if [[ "$type" == "persistent" ]]; then locked=yes; else locked=no; fi
        if [[ "$type" == "included" ]]; then installed=no; else installed=yes; fi
        printf '%s|%s|%s|%s|%s|%s|%s\n' \
            "$name" "$version" "$type" "$locked" \
            "pool/${archive##*/}" "$sum" "$installed" >> "$MANIFEST"
    done < <(package_names)
    log "Manifest written: $MANIFEST"
}

stage_to_esp() {
    local dest="${1:-}"
    [[ -n "$dest" ]] || die "stage requires a destination directory"
    [[ -f "$MANIFEST" ]] || die "Manifest missing: $MANIFEST (run 'manifest' first)"
    mkdir -p "$dest/pool"
    cp "$MANIFEST" "$dest/manifest.txt"
    cp "$POOL_DIR/"*.tar.gz "$dest/pool/"
    log "Staged package DVD at $dest"
}

verify_rootfs() {
    validate_conf
    local name version marker count=0
    while read -r name; do
        [[ "$(package_field "$name" 3)" == "persistent" ]] || continue
        version="$(package_field "$name" 2)"
        marker="$ROOTFS_DIR/var/lib/aether/packages/$name-$version.installed"
        [[ -f "$marker" ]] || die "Persistent package missing from rootfs: $name ($marker)"
        count=$((count + 1))
    done < <(package_names)
    log "Verified $count persistent package(s) in $ROOTFS_DIR"
}

list_packages() {
    validate_conf
    printf '%-16s %-10s %-12s %-8s %s\n' NAME VERSION TYPE LOCKED ARCHIVE
    local name version type locked archive
    while read -r name; do
        version="$(package_field "$name" 2)"
        type="$(package_field "$name" 3)"
        [[ "$type" == "persistent" ]] && locked=yes || locked=no
        archive="$(archive_for "$name")"
        if [[ -f "$archive" ]]; then state=ready; else state=pending; fi
        printf '%-16s %-10s %-12s %-8s %s (%s)\n' \
            "$name" "$version" "$type" "$locked" "${archive##*/}" "$state"
    done < <(package_names)
}

case "${1:-help}" in
    build)    build_all ;;
    install)  install_all ;;
    manifest) write_manifest ;;
    stage)    stage_to_esp "${2:-}" ;;
    verify)   verify_rootfs ;;
    list)     list_packages ;;
    all)      build_all; install_all; write_manifest ;;
    help)
        echo "Usage: $0 <build|install|manifest|stage DIR|verify|list|all>"
        echo "Overrides: ROOTFS_DIR, PACKAGE_OUT, PACKAGE_STAGE_ROOT, PACKAGES_CONF, DESTDIR"
        ;;
    *) die "Unknown package action: ${1:-}" ;;
esac
