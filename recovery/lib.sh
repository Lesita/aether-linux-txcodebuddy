#!/bin/sh
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Shared helpers for the Aether Linux recovery console.
# Sourced by init, menu.sh, info.sh and mount.sh.

RECOVERY_TITLE="Aether Linux Recovery"

clear_screen() {
    printf '\033[H\033[J'
}

header() {
    clear_screen
    printf '%s\n' "$RECOVERY_TITLE"
    printf '%s\n' "---------------------"
    printf '\n'
}

section() {
    printf '\n'
    printf '%s\n' "--- $1 ---"
}

pause() {
    printf '\n'
    printf 'Press ENTER to continue... '
    read -r _aether_dummy
}

have() {
    command -v "$1" >/dev/null 2>&1
}

# Print a single sysfs value or "unavailable".
# $1 = label, $2 = path
sysfs_value() {
    _aether_label="$1"
    _aether_path="$2"
    if [ -r "$_aether_path" ]; then
        _aether_val=$(head -n 1 "$_aether_path" 2>/dev/null)
        [ -n "$_aether_val" ] || _aether_val="unknown"
    else
        _aether_val="unavailable"
    fi
    printf '  %-18s %s\n' "$_aether_label" "$_aether_val"
}

# List devices below a sysfs bus directory with one attribute per device.
# $1 = bus path, $2 = attribute name
list_bus_attr() {
    _aether_bus="$1"
    _aether_attr="$2"
    _aether_found=0
    for _aether_dev in "$_aether_bus"/*; do
        [ -d "$_aether_dev" ] || continue
        _aether_found=1
        _aether_val=$(head -n 1 "$_aether_dev/$_aether_attr" 2>/dev/null)
        [ -n "$_aether_val" ] || _aether_val="unknown"
        printf '  %-16s %s\n' "${_aether_dev##*/}" "$_aether_val"
    done
    [ "$_aether_found" -eq 1 ] || printf '  none found\n'
}

mounted_at() {
    grep -q " $1 " /proc/mounts 2>/dev/null
}
