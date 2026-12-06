#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Aether Linux build driver. Dispatches to per-stage implementations.
#
# Usage: scripts/build.sh <bootstrap|kernel|rootfs|packages|image|test|clean>
# For TARGET_ARCH=x86_64, 'image' and 'test' use the UEFI implementations.

set -euo pipefail
# shellcheck source=lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

stage="${1:-help}"

case "$stage" in
    help)
        echo "Usage: $0 <bootstrap|kernel|rootfs|packages|image|test|clean>"
        echo "x86_64 targets use config/arch/x86_64-efi.conf for image and test."
        ;;
    bootstrap)
        load_config; ensure_dirs
        log "Bootstrapping toolchain for ${TARGET_ARCH}"
        not_implemented "bootstrap"
        ;;
    kernel)
        load_config; ensure_dirs
        log "Building Linux ${KERNEL_VERSION}"
        not_implemented "kernel"
        ;;
    rootfs)
        load_config; ensure_dirs
        log "Building base root filesystem"
        not_implemented "rootfs"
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
        log "Assembling ${IMAGE_NAME}"
        not_implemented "image"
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
