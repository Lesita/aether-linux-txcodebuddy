#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Windows-compatible command-line suite (the "win" front end).
# Pure shell, so it builds without a cross toolchain.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config

dest="${DESTDIR:-$ROOT/rootfs}"

install -D -m 0755 "$ROOT/packages/extra/wintools/win" "$dest/usr/bin/win"
mkdir -p "$dest/usr/share/aether/wintools"
cat > "$dest/usr/share/aether/wintools/README" <<'EOF'
Aether win tools
================

"win" maps familiar Microsoft Windows command-line verbs to Linux tools.
Run "win list" for the full map, or "win help" for usage.

The front end does not emulate Windows; it translates commands and reports any
missing tool with the package that provides it.
EOF

log "Windows-compatible command suite installed into $dest"
