# Packages

Per-package build recipes. Each recipe is a shell script that downloads, configures,
builds, and installs one component into the staging rootfs.

- `core/` — base system packages (libc, shell, core utilities).

The authoritative list of packages and versions is `config/packages.conf`.
