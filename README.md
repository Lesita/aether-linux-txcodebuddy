# Aether Linux
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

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

**Phase 1 — x86-64 UEFI boot path.** The project assembles a GPT disk image
with an EFI System Partition, GRUB EFI loader, kernel, and a minimal ext4 rootfs.
A recovery initramfs provides a management console with system information,
mount/chroot tools, and package management. Packages are classified as
`included` (DVD only), `provisioned` (DVD + OS image) or `persistent` (also
locked against removal by the installer). The installation DVD also carries an
optional KDE Plasma desktop, PKI / smart-card / Secure Boot / MDM toolkits, and
a Windows-compatible `win` command suite. A QEMU/OVMF smoke test is available.
The bootstrap toolchain is still a skeleton. See [docs/x86_64-efi.md](docs/x86_64-efi.md),
[docs/packages.md](docs/packages.md) and [docs/recovery.md](docs/recovery.md).

## Repository layout

| Path | Purpose |
| --- | --- |
| `bootstrap/` | Host tooling and the initial cross-compilation toolchain. |
| `kernel/` | Kernel sources, version pinning, patches, and defconfig. |
| `packages/` | Package recipes, the package list and the runtime installer. |
| `rootfs/` | Staged target root filesystem. |
| `scripts/` | Build orchestration and shared shell helpers. |
| `boot/` | GRUB EFI/legacy config and EFI fallback-path notes. |
| `recovery/` | Initramfs management console: menus, system info, mount/chroot tools. |
| `config/` | Global build config, package list, kernel defconfigs, and `arch/` target configs. |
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
make packages      # build archives; install provisioned/persistent into rootfs
make kernel        # build the kernel
make image         # assemble the bootable image (with the package DVD)
make image-x86_64-efi   # GPT + EFI System Partition disk image
make test-x86_64-efi    # boot it in QEMU with OVMF
```

See [docs/x86_64-efi.md](docs/x86_64-efi.md) for the boot path,
[docs/packages.md](docs/packages.md) for package classes and installer rules,
[docs/build-guide.md](docs/build-guide.md) for the walkthrough,
[docs/architecture.md](docs/architecture.md) for design decisions, and
[docs/README.md](docs/README.md) for the bilingual document index and the
documentation language policy.

## License

The build scripts and configuration are released under the terms in [LICENSE](LICENSE).
Individual upstream components (kernel, toolchain, userland) keep their own licenses.
