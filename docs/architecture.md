# Architecture

Aether Linux follows a classic staged, from-scratch build pipeline. Each stage
consumes only the outputs of earlier stages, which keeps the dependency graph
explicit and the result reproducible.

```
host toolchain  ->  cross toolchain  ->  kernel  ->  rootfs  ->  image
   (bootstrap/)       (bootstrap/)      (kernel/)    (packages/   (boot/
                                                     + rootfs/)    output/)
```

## Stages

1. **Bootstrap** — build a host-native cross compiler targeting `TARGET_TRIPLE`.
   This isolates the build from whatever toolchain happens to be installed.
2. **Kernel** — fetch the pinned Linux source, apply patches from `kernel/patches/`,
   and build with `config/kernel/aether_defconfig`.
3. **Root filesystem** — build each package from `config/packages.conf` into a
   staging tree under `rootfs/`, in dependency order.
4. **Image** — install the kernel and rootfs into a filesystem image, add the
   bootloader configuration from `boot/`, and emit the artifact to `output/`.

## Design decisions

- **Source-first.** No prebuilt binaries are trusted; everything is compiled
  locally from a pinned source and version.
- **Pinned versions.** All versions live in `config/` so upgrades are reviewable.
- **Reproducibility.** Builds use `SOURCE_DATE_EPOCH` and stable file ordering.
- **Staging over installation.** `rootfs/` is a plain directory tree, making it
  easy to inspect before it is packed into an image.

This document will grow as stages are implemented.
