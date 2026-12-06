# Aether Linux

> **Build the base. Own the stack.**

Aether Linux is a from-scratch Linux distribution project. The goal is to produce a
small, understandable, fully reproducible operating system image built directly from
source — with no binary packages taken on faith.

## Goals

- **Reproducible builds** — the same inputs always produce the same image.
- **Minimal and legible** — every component in the image has a known origin.
- **Educational** — the build process is documented and hackable end to end.
- **Self-hosting** — once bootstrapped, Aether can rebuild itself.

## Project status

**Phase 0 — Foundation.** Directory layout, configuration schema, and build
orchestration skeletons are in place. No packages are built yet.

## Repository layout

| Path | Purpose |
| --- | --- |
| `bootstrap/` | Host tooling and the initial cross-compilation toolchain. |
| `kernel/` | Kernel sources, version pinning, patches, and defconfig. |
| `packages/` | Package recipes (`core/` for the base system). |
| `rootfs/` | Staged target root filesystem. |
| `scripts/` | Build orchestration and shared shell helpers. |
| `boot/` | Bootloader and ISO/ imaging configuration. |
| `config/` | Global build and package-list configuration. |
| `tools/` | Host-side utilities used by the build. |
| `output/` | Generated artifacts (ignored by version control). |
| `tests/` | Image boot and regression tests. |
| `docs/` | Architecture and build documentation. |

## Quick start

```sh
cp config/build.conf.example config/build.conf
make help
make bootstrap     # build host toolchain
make rootfs        # build the base root filesystem
make kernel        # build the kernel
make image         # assemble the bootable image
```

See [docs/build-guide.md](docs/build-guide.md) for the full walkthrough and
[docs/architecture.md](docs/architecture.md) for design decisions.

## License

The build scripts and configuration are released under the terms in [LICENSE](LICENSE).
Individual upstream components (kernel, toolchain, userland) keep their own licenses.
