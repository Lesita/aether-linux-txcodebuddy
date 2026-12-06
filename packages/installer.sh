#!/bin/sh
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Aether Linux package installer (runs under BusyBox ash in the recovery env).
#
# Reads the manifest shipped on the installation DVD and enforces package
# classes: persistent packages are locked and can never be removed.
#
# Usage: installer.sh <list|install NAME|remove NAME|verify|help>
# Environment:
#   AETHER_MANIFEST  manifest path (auto-detected when unset)
#   AETHER_ROOT      target root filesystem (auto-detected when unset)

MANIFEST=""
ROOT=""

find_manifest() {
    [ -n "$AETHER_MANIFEST" ] && [ -f "$AETHER_MANIFEST" ] && {
        MANIFEST="$AETHER_MANIFEST"; return 0
    }
    for p in \
        /EFI/AETHER/packages/manifest.txt \
        /mnt/aether/boot/efi/EFI/AETHER/packages/manifest.txt \
        /run/aether/packages/manifest.txt \
        /packages/manifest.txt
    do
        [ -f "$p" ] && { MANIFEST="$p"; return 0; }
    done
    printf 'error: package manifest not found; mount the installation DVD first\n' >&2
    return 1
}

find_root() {
    if [ -n "$AETHER_ROOT" ]; then
        ROOT="$AETHER_ROOT"
    elif grep -q ' /mnt/aether ' /proc/mounts 2>/dev/null; then
        ROOT=/mnt/aether
    else
        ROOT=/
    fi
    [ -d "$ROOT" ] || {
        printf 'error: target root %s does not exist\n' "$ROOT" >&2
        return 1
    }
}

get_entry() {
    awk -F'|' -v n="$1" '!/^#/ && NF >= 7 && $1 == n {print $2, $3, $4, $5; exit}' "$MANIFEST"
}

marker_path() {
    # $1 = name, $2 = version
    printf '%s/var/lib/aether/packages/%s-%s.installed' "$ROOT" "$1" "$2"
}

archive_path() {
    printf '%s/%s' "$(dirname "$MANIFEST")" "$1"
}

print_types() {
    cat <<'EOF'
Package classes:
  included     On the DVD only; not pre-installed into the OS image.
  provisioned  On the DVD and pre-installed into the OS image; removable.
  persistent   On the DVD and pre-installed into the OS image; LOCKED and
               cannot be removed by the installer.
EOF
}

do_list() {
    printf '%-16s %-10s %-12s %-7s %s\n' NAME VERSION TYPE LOCKED INSTALLED
    awk -F'|' '!/^#/ && NF >= 7 {print $1, $2, $3, $4, $7}' "$MANIFEST" |
    while read -r name version type locked installed; do
        state=no
        [ -f "$(marker_path "$name" "$version")" ] && state=yes
        printf '%-16s %-10s %-12s %-7s %s\n' "$name" "$version" "$type" "$locked" "$state"
    done
    printf '\n'
    print_types
}

do_install() {
    local_name="$1"
    [ -n "$local_name" ] || {
        printf 'usage: installer.sh install NAME\n' >&2; return 1
    }
    entry=$(get_entry "$local_name")
    [ -n "$entry" ] || {
        printf 'error: unknown package: %s\n' "$local_name" >&2; return 1
    }
    set -- $entry
    version=$1; type=$2; locked=$3; archive=$4
    archive_file=$(archive_path "$archive")
    [ -f "$archive_file" ] || {
        printf 'error: package archive missing: %s\n' "$archive_file" >&2; return 1
    }
    printf 'Installing %s %s (%s) into %s\n' "$local_name" "$version" "$type" "$ROOT"
    mkdir -p "$(dirname "$(marker_path "$local_name" "$version")")"
    tar -xzf "$archive_file" -C "$ROOT" || {
        printf 'error: failed to extract %s\n' "$archive_file" >&2; return 1
    }
    cat > "$(marker_path "$local_name" "$version")" <<EOF
name='$local_name'
version='$version'
type='$type'
installed='yes'
EOF
    printf 'Done. %s is now installed.\n' "$local_name"
}

do_remove() {
    local_name="$1"
    [ -n "$local_name" ] || {
        printf 'usage: installer.sh remove NAME\n' >&2; return 1
    }
    entry=$(get_entry "$local_name")
    [ -n "$entry" ] || {
        printf 'error: unknown package: %s\n' "$local_name" >&2; return 1
    }
    set -- $entry
    version=$1; type=$2; locked=$3; archive=$4
    if [ "$locked" = yes ]; then
        printf "error: '%s' is a persistent package and cannot be removed by the installer.\n" "$local_name" >&2
        return 1
    fi
    archive_file=$(archive_path "$archive")
    [ -f "$archive_file" ] || {
        printf 'error: package archive missing: %s\n' "$archive_file" >&2; return 1
    }
    printf 'Removing %s %s (%s) from %s\n' "$local_name" "$version" "$type" "$ROOT"
    tar -tzf "$archive_file" | while IFS= read -r path; do
        path=${path#./}
        [ -n "$path" ] || continue
        case "$path" in */) continue ;; esac
        rm -f "$ROOT/$path"
    done
    rm -f "$(marker_path "$local_name" "$version")"
    printf 'Done. %s has been removed.\n' "$local_name"
}

do_verify() {
    result=$(awk -F'|' '!/^#/ && NF >= 7 && $3 == "persistent" {print $1, $2}' "$MANIFEST" |
    while read -r name version; do
        if [ -f "$(marker_path "$name" "$version")" ]; then
            printf 'ok       %s %s (persistent)\n' "$name" "$version"
        else
            printf 'MISSING  %s %s (persistent)\n' "$name" "$version"
        fi
    done)
    [ -n "$result" ] && printf '%s\n' "$result"
    if printf '%s\n' "$result" | grep -q '^MISSING'; then
        printf 'error: persistent packages are missing from %s\n' "$ROOT" >&2
        return 1
    fi
    printf 'Persistent package verification passed.\n'
}

find_manifest || exit 1
find_root || exit 1

case "${1:-help}" in
    list)    do_list ;;
    install) shift; do_install "${1:-}" ;;
    remove)  shift; do_remove "${1:-}" ;;
    verify)  do_verify ;;
    types)   print_types ;;
    help)
        cat <<'EOF'
Usage: installer.sh <list|install NAME|remove NAME|verify|types|help>
AETHER_MANIFEST and AETHER_ROOT can override auto-detection.
EOF
        ;;
    *)
        printf 'error: unknown command: %s\n' "$1" >&2
        exit 1
        ;;
esac
