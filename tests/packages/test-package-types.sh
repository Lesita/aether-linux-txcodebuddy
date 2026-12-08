#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Regression test for the three package classes and installer lock enforcement.
# Runs entirely in a temporary workspace; no toolchain or network required.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

PKG_OUT="$WORK/packages"
STAGE_ROOT="$WORK/stage"
ROOTFS="$WORK/rootfs"
TARGET="$WORK/target"
mkdir -p "$PKG_OUT" "$STAGE_ROOT" "$ROOTFS" "$TARGET"

export PACKAGE_OUT="$PKG_OUT"
export PACKAGE_STAGE_ROOT="$STAGE_ROOT"
export ROOTFS_DIR="$ROOTFS"
export AETHER_MANIFEST="$PKG_OUT/manifest.txt"
export AETHER_ROOT="$TARGET"

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
assert_file() { [[ -f "$1" ]] || fail "missing file: $1"; }
assert_no_file() { [[ ! -e "$1" ]] || fail "unexpected file: $1"; }
assert_grep() { grep -q "$1" "$2" || fail "expected '$1' in $2"; }

# Upstream recipes need a cross toolchain; seed their staging trees so the
# packaging logic can be exercised without one. Local recipes are built for real.
for pkg in musl-1.2.4 busybox-1.36.1 dropbear-2024.86 \
           kde-frameworks-6.35.0 kde-plasma-6.8.0 kde-gear-26.12.0 sddm-0.21.0 \
           aether-pki-3.5.4 aether-smartcard-2.3.1 aether-secureboot-0.9.5 \
           aether-mdm-5.15.0; do
    d="$STAGE_ROOT/$pkg/destdir/usr/lib"
    mkdir -p "$d"
    printf '%s\n' "$pkg" > "$d/$pkg.marker"
done

printf '[1/5] Building package pool\n'
"$ROOT/scripts/packages.sh" all >/dev/null
for archive in musl-1.2.4 busybox-1.36.1 dropbear-2024.86 \
               aether-utils-0.1.0 aether-diag-0.1.0; do
    assert_file "$PKG_OUT/pool/$archive.tar.gz"
done
assert_file "$PKG_OUT/manifest.txt"

printf '[2/5] Checking manifest classes\n'
assert_grep '^musl|1.2.4|persistent|yes|' "$PKG_OUT/manifest.txt"
assert_grep '^busybox|1.36.1|persistent|yes|' "$PKG_OUT/manifest.txt"
assert_grep '^dropbear|2024.86|provisioned|no|' "$PKG_OUT/manifest.txt"
assert_grep '^aether-utils|0.1.0|provisioned|no|' "$PKG_OUT/manifest.txt"
assert_grep '^aether-diag|0.1.0|included|no|.*|no$' "$PKG_OUT/manifest.txt"
expected_total=$(awk -F'|' '!/^#/ && NF >= 5' "$ROOT/config/packages.conf" | wc -l)
expected_included=$(awk -F'|' '!/^#/ && $3 == "included"' "$ROOT/config/packages.conf" | wc -l)
expected_installed=$((expected_total - expected_included))
expected_persistent=$(awk -F'|' '!/^#/ && $3 == "persistent"' "$ROOT/config/packages.conf" | wc -l)
[[ "$(grep -vc '^#' "$PKG_OUT/manifest.txt")" -eq "$expected_total" ]] ||
    fail "manifest should list $expected_total packages"
[[ "$(grep -c '|yes$' "$PKG_OUT/manifest.txt")" -eq "$expected_installed" ]] ||
    fail "expected $expected_installed packages installed into the OS image"
[[ "$(grep -c '|persistent|' "$PKG_OUT/manifest.txt")" -eq "$expected_persistent" ]] ||
    fail "expected $expected_persistent persistent packages"

printf '[3/5] Checking what entered the OS image\n'
assert_file "$ROOTFS/var/lib/aether/packages/musl-1.2.4.installed"
assert_file "$ROOTFS/var/lib/aether/packages/busybox-1.36.1.installed"
assert_file "$ROOTFS/var/lib/aether/packages/dropbear-2024.86.installed"
assert_file "$ROOTFS/var/lib/aether/packages/aether-utils-0.1.0.installed"
assert_file "$ROOTFS/usr/sbin/aether-release"
assert_no_file "$ROOTFS/var/lib/aether/packages/aether-diag-0.1.0.installed"
assert_no_file "$ROOTFS/usr/sbin/aether-hwinfo"
"$ROOT/scripts/packages.sh" verify >/dev/null

printf '[4/5] Testing installer install/remove/lock\n'
sh "$ROOT/packages/installer.sh" install aether-diag >/dev/null
assert_file "$TARGET/usr/sbin/aether-hwinfo"
sh "$ROOT/packages/installer.sh" install musl >/dev/null
sh "$ROOT/packages/installer.sh" install busybox >/dev/null
sh "$ROOT/packages/installer.sh" verify >/dev/null

if sh "$ROOT/packages/installer.sh" remove busybox >"$WORK/remove.log" 2>&1; then
    fail "installer removed a persistent package"
fi
assert_grep 'persistent package and cannot be removed' "$WORK/remove.log"
assert_file "$TARGET/var/lib/aether/packages/busybox-1.36.1.installed"

sh "$ROOT/packages/installer.sh" install aether-utils >/dev/null
assert_file "$TARGET/usr/sbin/aether-pkg"
sh "$ROOT/packages/installer.sh" remove aether-utils >/dev/null
assert_no_file "$TARGET/usr/sbin/aether-pkg"
assert_no_file "$TARGET/var/lib/aether/packages/aether-utils-0.1.0.installed"

rm -f "$TARGET/var/lib/aether/packages/musl-1.2.4.installed"
if sh "$ROOT/packages/installer.sh" verify >"$WORK/verify.log" 2>&1; then
    fail "verify passed with a missing persistent package"
fi
assert_grep '^MISSING' "$WORK/verify.log"

printf '[5/5] Testing DVD staging\n'
"$ROOT/scripts/packages.sh" stage "$WORK/dvd/EFI/AETHER/packages" >/dev/null
assert_file "$WORK/dvd/EFI/AETHER/packages/manifest.txt"
assert_file "$WORK/dvd/EFI/AETHER/packages/pool/aether-diag-0.1.0.tar.gz"
assert_file "$WORK/dvd/EFI/AETHER/packages/pool/busybox-1.36.1.tar.gz"

printf 'PASS: package classes, image contents, installer lock and DVD staging\n'
