#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Optional hardware diagnostics, shipped on the DVD but not pre-installed.
# Pure shell, so it builds without a cross toolchain.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config

dest="${DESTDIR:-$ROOT/rootfs}"
mkdir -p "$dest/usr/sbin"

cat > "$dest/usr/sbin/aether-hwinfo" <<'EOF'
#!/bin/sh
# Minimal hardware report using only sysfs/procfs (no lspci/lsusb needed).
printf 'CPU:    '
grep -m1 '^model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2- || printf 'unknown\n'
printf 'Memory: '
grep -m1 '^MemTotal' /proc/meminfo 2>/dev/null || printf 'unknown\n'

printf '\nPCI devices:\n'
_found=0
for dev in /sys/bus/pci/devices/*; do
    [ -d "$dev" ] || continue
    _found=1
    printf '  %-12s vendor=%s device=%s class=%s\n' "${dev##*/}" \
        "$(cat "$dev/vendor" 2>/dev/null)" \
        "$(cat "$dev/device" 2>/dev/null)" \
        "$(cat "$dev/class" 2>/dev/null)"
done
[ "$_found" -eq 1 ] || printf '  none\n'

printf '\nUSB devices:\n'
_found=0
for dev in /sys/bus/usb/devices/*; do
    [ -d "$dev" ] || continue
    [ -r "$dev/idVendor" ] || continue
    _found=1
    printf '  %-12s %s:%s %s\n' "${dev##*/}" \
        "$(cat "$dev/idVendor" 2>/dev/null)" \
        "$(cat "$dev/idProduct" 2>/dev/null)" \
        "$(cat "$dev/product" 2>/dev/null)"
done
[ "$_found" -eq 1 ] || printf '  none\n'
EOF
chmod +x "$dest/usr/sbin/aether-hwinfo"

log "aether-diag installed into $dest"
