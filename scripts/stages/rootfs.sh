#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Aether Linux rootfs stage: build the static BusyBox userland with the musl
# toolchain and install it, plus the musl runtime, into rootfs/.
#
# Output: rootfs/{bin,sbin,usr/{bin,sbin,lib,include},lib}/... and one
# /var/lib/aether/packages/<name>-<version>.installed marker per base package.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

load_config
ensure_dirs

version="${BUSYBOX_VERSION:?BUSYBOX_VERSION not set}"
tarball="$(source_tarball "busybox-${version}.tar.bz2")"
src="$ROOT/bootstrap/build/busybox-${version}-src"
toolchain="$ROOT/bootstrap/toolchain/musl"
cc="$toolchain/bin/musl-gcc"
rootfs="$ROOT/rootfs"

[[ -x "$cc" ]] || die "musl toolchain missing: $cc (run 'make bootstrap' first)"

verify_vendored "$tarball"

if [[ ! -d "$src" ]]; then
    mkdir -p "$src"
    tar -xf "$tarball" -C "$src" --strip-components=1
fi

log "Configuring BusyBox $version (static, ash, getty, ip, tar, fdisk)"
make -C "$src" -s defconfig

# BusyBox 1.36 does not ship scripts/config; set symbols directly.
set_opt() {
    local sym="$1" val="$2" f="$src/.config"
    if grep -q "^CONFIG_${sym}=" "$f"; then
        sed -i "s/^CONFIG_${sym}=.*/CONFIG_${sym}=${val}/" "$f"
    elif grep -q "^# CONFIG_${sym} is not set" "$f"; then
        [[ "$val" == "y" ]] && sed -i "s/^# CONFIG_${sym} is not set/CONFIG_${sym}=y/" "$f"
    else
        printf 'CONFIG_%s=%s\n' "$sym" "$val" >> "$f"
    fi
}

for sym in STATIC ASH SH_IS_ASH ASH_JOB_CONTROL ASH_ECHO GETTY LOGIN HOSTNAME \
           PASSWD MOUNT UMOUNT TAR GZIP XZ ZSTD FDISK FINDFS BLKID IP IFCONFIG \
           UDHCPC PING DMESG FREE PS HEXDUMP STRINGS VI LESS DIFF CHROOT DD \
           STTY KILLALL SYSCTL HWCLOCK CROND CRONTAB RSYSLOG; do
    set_opt "$sym" y
done
set_opt TC n
# `yes` is killed by SIGPIPE once kconfig stops reading; with pipefail that
# would abort the build, so the exit status is checked through the result.
yes '' | make -C "$src" -s oldconfig >/dev/null 2>&1 || true
grep -q '^CONFIG_STATIC=y' "$src/.config" || die "BusyBox CONFIG_STATIC did not stick"

log "Compiling BusyBox $version with $cc"
make -C "$src" -j"${JOBS:-$(nproc)}" CC="$cc" HOSTCC=gcc 2>&1 | tail -3

log "Installing BusyBox applets into $rootfs"
make -C "$src" -s CONFIG_PREFIX="$rootfs" install
[[ -x "$rootfs/bin/busybox" ]] || die "BusyBox binary was not installed"

# Filesystem skeleton. /dev, /proc and /sys are empty mount points: /init
# mounts devtmpfs, procfs and sysfs on them, so they must exist in the image
# even though nothing is stored in them. Without them the kernel boots and
# init dies at its first mount, which is why make-image.sh checks for them.
log "Creating filesystem skeleton"
mkdir -p "$rootfs"/dev "$rootfs"/proc "$rootfs"/sys "$rootfs"/run "$rootfs"/tmp \
         "$rootfs"/root "$rootfs"/mnt "$rootfs"/boot "$rootfs"/home "$rootfs"/srv \
         "$rootfs"/opt "$rootfs"/var/log "$rootfs"/var/tmp "$rootfs"/var/cache \
         "$rootfs"/var/run
chmod 1777 "$rootfs/tmp" "$rootfs/var/tmp"
chmod 700 "$rootfs/root"

# musl runtime + development files: dynamic packages built later link against it.
log "Installing musl $MUSL_VERSION runtime into $rootfs"
mkdir -p "$rootfs/lib" "$rootfs/usr/lib" "$rootfs/usr/include"
# Same layout musl installs: libc.so is the dynamic linker itself, and
# ld-musl-x86_64.so.1 is the name the ELF interpreter asks for.
rm -f "$rootfs/lib/libc.so" "$rootfs/lib/ld-musl-x86_64.so.1"
cp -f "$toolchain/lib/libc.so" "$rootfs/lib/libc.so"
ln -sf libc.so "$rootfs/lib/ld-musl-x86_64.so.1"
cp -f "$toolchain/lib/libc.a" "$rootfs/usr/lib/libc.a"
rsync -a --delete "$toolchain/include/" "$rootfs/usr/include/"

chmod +x "$rootfs/init"

# Base-package markers: the base userland is installed by construction.
marker_dir="$rootfs/var/lib/aether/packages"
mkdir -p "$marker_dir"
write_marker() {
    local name="$1" ver="$2" type="$3"
    cat > "$marker_dir/$name-$ver.installed" <<EOF
name='$name'
version='$ver'
type='$type'
installed='yes'
EOF
}
write_marker musl "$MUSL_VERSION" persistent
write_marker busybox "$version" persistent

mkdir -p "$rootfs/usr/lib/aether"
{
    printf 'busybox_version=%s\n' "$version"
    printf 'busybox_sha256=%s\n' "$(sha256sum "$tarball" | awk '{print $1}')"
    printf 'busybox_bytes=%s\n' "$(stat -c %s "$rootfs/bin/busybox")"
    printf 'musl_version=%s\n' "$MUSL_VERSION"
    printf 'compiler=%s\n' "$("$cc" --version | head -1)"
    printf 'applets=%s\n' "$(find "$rootfs/bin" "$rootfs/sbin" "$rootfs/usr/bin" "$rootfs/usr/sbin" -type l | wc -l)"
    printf 'built=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
} > "$rootfs/usr/lib/aether/userland-build.txt"

log "BusyBox: $(du -h "$rootfs/bin/busybox" | cut -f1), applets: $(find "$rootfs/bin" "$rootfs/sbin" -type l | wc -l)"
log "Root filesystem stage complete: $rootfs"
