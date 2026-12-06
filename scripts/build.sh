#!/usr/bin/env bash
# Aether Linux build driver. Dispatches to per-stage implementations.
#
# Usage: scripts/build.sh <bootstrap|kernel|rootfs|image|test|clean>

set -euo pipefail
# shellcheck source=lib/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

stage="${1:-help}"

case "$stage" in
    help)
        echo "Usage: $0 <bootstrap|kernel|rootfs|image|test|clean>"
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
    image)
        load_config; ensure_dirs
        log "Assembling ${IMAGE_NAME}"
        not_implemented "image"
        ;;
    test)
        load_config
        log "Running test suite"
        not_implemented "test"
        ;;
    clean)
        load_config
        log "Cleaning generated artifacts"
        not_implemented "clean"
        ;;
    *)
        die "Unknown stage: $stage"
        ;;
esac
