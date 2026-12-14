#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Verify that every vendored upstream source is present and unmodified.
#
# The build never downloads anything: if a digest here does not match, the
# source tree is wrong and the build would not be reproducible.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

load_config

sums="$ROOT/sources/SHA256SUMS"
[[ -f "$sums" ]] || die "Missing sources/SHA256SUMS"

cd "$ROOT/sources/upstream"
fail=0
while read -r expected name; do
    [[ -n "${name:-}" ]] || continue
    if [[ ! -f "$name" ]]; then
        warn "MISSING  $name"
        fail=1
        continue
    fi
    actual="$(sha256sum "$name" | awk '{print $1}')"
    if [[ "$actual" == "$expected" ]]; then
        printf 'ok       %-28s %s\n' "$name" "${actual:0:16}"
    else
        warn "MISMATCH $name"
        printf '         expected %s\n         actual   %s\n' "$expected" "$actual" >&2
        fail=1
    fi
done < "$sums"

# Every tarball in the directory must be covered by the manifest, so a source
# cannot be added to the tree without pinning its digest.
while read -r file; do
    base="${file##*/}"
    [[ "$base" == "sha256sums.asc" ]] && continue
    grep -q " $base\$" "$sums" || { warn "UNPINNED $base (not in sources/SHA256SUMS)"; fail=1; }
done < <(find . -maxdepth 1 -name '*.tar.*' | sort)

(( fail == 0 )) || die "Vendored source verification failed"
log "All vendored sources verified ($(wc -l < "$sums") tarballs)"
