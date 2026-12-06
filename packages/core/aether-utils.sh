#!/usr/bin/env bash
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Small, always-useful utilities shipped as a provisioned package.
# Pure shell, so it builds without a cross toolchain.

set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts/lib" && pwd)/common.sh"
load_config

dest="${DESTDIR:-$ROOT/rootfs}"
mkdir -p "$dest/usr/sbin" "$dest/usr/lib/aether"

cat > "$dest/usr/lib/aether/release" <<EOF
NAME="${DISTRO_NAME:-Aether Linux}"
VERSION="${DISTRO_VERSION:-0.1.0-dev}"
ID="${DISTRO_ID:-aether}"
EOF

cat > "$dest/usr/sbin/aether-release" <<'EOF'
#!/bin/sh
# Print the release identity recorded at package build time.
if [ -r /usr/lib/aether/release ]; then
    . /usr/lib/aether/release
    printf '%s %s (%s)\n' "$NAME" "$VERSION" "$ID"
else
    printf 'Aether Linux (release metadata missing)\n'
fi
EOF
chmod +x "$dest/usr/sbin/aether-release"

cat > "$dest/usr/sbin/aether-pkg" <<'EOF'
#!/bin/sh
# List packages recorded as installed in this root filesystem.
marker_dir=/var/lib/aether/packages
if [ ! -d "$marker_dir" ]; then
    printf 'No package markers found in %s\n' "$marker_dir"
    exit 0
fi
printf '%-16s %-10s %-12s\n' NAME VERSION TYPE
for marker in "$marker_dir"/*; do
    [ -f "$marker" ] || continue
    . "$marker"
    printf '%-16s %-10s %-12s\n' "$name" "$version" "$type"
done
EOF
chmod +x "$dest/usr/sbin/aether-pkg"

log "aether-utils installed into $dest"
