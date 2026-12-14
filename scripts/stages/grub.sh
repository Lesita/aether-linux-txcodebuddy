#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Aether Linux bootloader stage: build GRUB from the vendored source so that
# the EFI application on the ESP and the DVD is produced by this tree, not
# taken from the build host's distribution.
#
# Output: bootstrap/toolchain/grub/{bin/grub-mkimage,lib/grub/x86_64-efi/*.mod}

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

load_config
ensure_dirs

version="${GRUB_VERSION:-2.12}"
tarball="$ROOT/sources/upstream/grub-${version}.tar.xz"
src="$ROOT/sources/grub-${version}"
prefix="$ROOT/bootstrap/toolchain/grub"
stamp="$prefix/.aether-grub"

[[ -f "$tarball" ]] || die "Vendored GRUB source missing: $tarball"

if [[ -x "$prefix/bin/grub-mkimage" && -f "$stamp" ]] && grep -qx "grub $version" "$stamp" 2>/dev/null; then
    log "GRUB $version already built at $prefix"
    exit 0
fi

if [[ ! -d "$src" ]]; then
    log "Extracting grub-${version}.tar.xz"
    tar -xJf "$tarball" -C "$ROOT/sources"
fi

# grub-2.12.tar.xz omits grub-core/extra_deps.lst, which the release build
# expects to concatenate into syminfo.lst before genmoddep.awk parses it.
# The file's only job is to add extra module dependencies; this build links a
# fixed module set through grub-mkimage, so an empty file is correct here.
# It must be empty: any content becomes genmoddep input and fails the parse.
: > "$src/grub-core/extra_deps.lst"

# genmoddep.awk uses asorti(), a gawk extension; mawk (Ubuntu's default awk)
# fails with "function asorti never defined".
command -v gawk >/dev/null 2>&1 || die "gawk is required to build GRUB (genmoddep.awk uses asorti)"

log "Configuring GRUB $version (x86_64-efi, prefix=$prefix)"
(
    cd "$src"
    ./configure --target=x86_64 --with-platform=efi --prefix="$prefix" \
        --disable-nls --disable-werror
    log "Compiling GRUB $version"
    make -j"${JOBS:-$(nproc)}" AWK=gawk
    make install AWK=gawk
)

[[ -x "$prefix/bin/grub-mkimage" ]] || die "grub-mkimage missing after install"
mods="$(find "$prefix/lib/grub/x86_64-efi" -name '*.mod' | wc -l)"
[[ "$mods" -gt 100 ]] || die "GRUB module set looks truncated: $mods modules"

{
    printf 'grub %s\n' "$version"
    printf 'platform x86_64-efi\n'
    printf 'modules %s\n' "$mods"
    printf 'sha256 %s\n' "$(sha256sum "$tarball" | awk '{print $1}')"
    printf 'built %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
} > "$stamp"

log "GRUB ready: $prefix/bin/grub-mkimage ($mods modules)"
"$prefix/bin/grub-mkimage" --version
