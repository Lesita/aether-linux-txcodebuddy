#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Aether Linux build driver. Dispatches to per-stage implementations.
#
# Usage: scripts/build.sh <sources|bootstrap|grub|kernel|rootfs|packages|image|dvd|publish|test|clean>
# For TARGET_ARCH=x86_64, 'image' and 'test' use the UEFI implementations.

set -euo pipefail
# shellcheck source=lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

stage="${1:-help}"

case "$stage" in
    help)
        echo "Usage: $0 <sources|bootstrap|grub|kernel|rootfs|packages|image|dvd|publish|test|clean>"
        echo "x86_64 targets use config/arch/x86_64-efi.conf for image and test."
        ;;
    bootstrap)
        load_config; ensure_dirs
        log "Bootstrapping musl toolchain for ${TARGET_ARCH}"
        exec "$ROOT/scripts/stages/bootstrap.sh"
        ;;
    kernel)
        load_config; ensure_dirs
        log "Building Linux ${KERNEL_VERSION}"
        exec "$ROOT/scripts/stages/kernel.sh"
        ;;
    rootfs)
        load_config; ensure_dirs
        log "Building base root filesystem"
        exec "$ROOT/scripts/stages/rootfs.sh"
        ;;
    grub)
        load_config; ensure_dirs
        log "Building GRUB ${GRUB_VERSION:-2.12} (x86_64-efi) from source"
        exec "$ROOT/scripts/stages/grub.sh"
        ;;
    sources|verify-sources)
        load_config
        exec "$ROOT/scripts/verify-sources.sh"
        ;;
    packages)
        load_config; ensure_dirs
        log "Building package pool and installing OS packages"
        exec "$ROOT/scripts/packages.sh" all
        ;;
    image)
        load_config; ensure_dirs
        if [[ "${TARGET_ARCH}" == "x86_64" && -f "$ROOT/config/arch/x86_64-efi.conf" ]]; then
            log "Dispatching to x86_64 UEFI image assembler"
            exec "$ROOT/scripts/arch/x86_64-efi/make-image.sh"
        fi
        die "No image implementation for TARGET_ARCH=${TARGET_ARCH}"
        ;;
    dvd)
        load_config; ensure_dirs
        exec "$ROOT/scripts/arch/x86_64-efi/make-iso.sh"
        ;;
    publish)
        load_config
        exec "$ROOT/scripts/publish-artifacts.sh"
        ;;
    test)
        load_config
        if [[ "${TARGET_ARCH}" == "x86_64" && -f "$ROOT/config/arch/x86_64-efi.conf" ]]; then
            exec "$ROOT/tests/x86_64-efi/boot-test.sh"
        fi
        log "Running test suite"
        not_implemented "test"
        ;;
    clean)
        load_config
        log "Cleaning generated artifacts in ${OUTPUT_DIR}/"
        find "$ROOT/$OUTPUT_DIR" -mindepth 1 ! -name .gitkeep -exec rm -rf {} + 2>/dev/null || true
        log "Clean complete"
        ;;
    *)
        die "Unknown stage: $stage"
        ;;
esac
