#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Boot an Aether x86_64 UEFI image under QEMU with OVMF and wait for a login.
# Exits 0 when the serial console shows the expected banner/login prompt.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../../scripts/lib/common.sh
source "$SCRIPT_DIR/../../scripts/lib/common.sh"

load_config
# shellcheck source=../../config/arch/x86_64-efi.conf
source "$ROOT/config/arch/x86_64-efi.conf"

image="$ROOT/$OUTPUT_DIR/$IMAGE_NAME"
[[ -f "$image" ]] || die "Image not found: $image (run 'make image-x86_64-efi' first)"

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
    warn "qemu-system-x86_64 not installed; skipping UEFI boot test"
    exit 0
fi

code=""
vars=""
for candidate in \
    /usr/share/OVMF/OVMF_CODE_4M.fd \
    /usr/share/OVMF/OVMF_CODE.fd \
    /usr/share/qemu/OVMF.fd; do
    if [[ -f "$candidate" ]]; then code="$candidate"; break; fi
done
for candidate in \
    /usr/share/OVMF/OVMF_VARS_4M.fd \
    /usr/share/OVMF/OVMF_VARS.fd; do
    if [[ -f "$candidate" ]]; then vars="$candidate"; break; fi
done

if [[ -z "$code" || -z "$vars" ]]; then
    warn "OVMF firmware not found; skipping UEFI boot test"
    exit 0
fi

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT
cp "$vars" "$tmpdir/OVMF_VARS.fd"
logfile="$tmpdir/boot.log"
timeout_secs="${TEST_TIMEOUT_SECS:-180}"

log "Booting $image under OVMF for up to ${timeout_secs}s"

set +e
timeout -s TERM "$timeout_secs" qemu-system-x86_64 \
    -machine q35,accel=tcg \
    -cpu qemu64 \
    -m 512 \
    -drive "if=pflash,format=raw,readonly=on,file=$code" \
    -drive "if=pflash,format=raw,file=$tmpdir/OVMF_VARS.fd" \
    -drive "file=$image,format=raw,if=virtio" \
    -nographic -serial mon:stdio -display none \
    -net none \
    </dev/null 2>&1 | tee "$logfile"
set -e

# The GRUB menu itself contains "Aether Linux", so only accept the banner
# printed by /init or a real login prompt as evidence that the kernel booted.
if grep -Eqi 'Aether Linux - boot complete|login:' "$logfile"; then
    log "PASS: Aether Linux reached the login prompt"
else
    warn "FAIL: no Aether banner/login seen in ${timeout_secs}s"
    exit 1
fi
