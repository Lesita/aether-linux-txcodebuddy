# Committed build artifacts
> Language: English | [繁體中文（臺灣）](artifacts.zh-TW.md)

A distribution that only exists as shell scripts is not a distribution. This
repository therefore commits the actual outputs of the build in `artifacts/`,
and keeps only the two media images out of Git because of their size.

## What is committed

| Path | What it is | Produced by |
| --- | --- | --- |
| `artifacts/kernel/<release>/bzImage` | Bootable compressed kernel image | `make kernel` |
| `artifacts/kernel/<release>/System.map.xz` | Symbol table matching that exact image | `make kernel` |
| `artifacts/kernel/<release>/config-<release>` | Resolved `.config` used for the build | `make kernel` |
| `artifacts/kernel/<release>/modules-<release>.tar.zst` | 32 loadable modules with `modules.dep` | `make kernel` |
| `artifacts/kernel/<release>/kernel-build.txt` | Version, tarball SHA-256, compiler, sizes | `make kernel` |
| `artifacts/userland/x86_64/busybox-<ver>-static` | The system userland, statically linked | `make rootfs` |
| `artifacts/userland/x86_64/dropbear-<ver>-static` | SSH server/client binaries | `make packages` |
| `artifacts/initramfs/x86_64/recovery.cpio.gz` | Recovery console initramfs | `make image` |
| `artifacts/packages/x86_64/pool/*.tar.gz` | The six package archives | `make packages` |
| `artifacts/packages/x86_64/manifest.txt` | Package classes, lock flags, checksums | `make packages` |
| `artifacts/SHA256SUMS` | Checksums of everything above | `make publish` |
| `artifacts/INVENTORY.txt` | Generated file listing with byte sizes | `make publish` |

## What is not committed

| Artifact | Size | Where it lives |
| --- | --- | --- |
| `aether-0.1.0-dev-x86_64-efi.img` | 512 MiB | GitHub release assets |
| `aether-0.1.0-dev-x86_64-dvd.iso` | 23 MiB | GitHub release assets |

Both are reproducible with `make image` and `make dvd`. Git stores content, not
disk images; a 512 MiB blob would be cloned by every contributor forever.

## Verifying the committed tree

```sh
cd artifacts && sha256sum -c SHA256SUMS
```

Every entry must print `OK`. The kernel digest can also be checked against the
upstream tarball recorded in `kernel-build.txt`:

```sh
sha256sum sources/linux-7.3.8.tar.xz     # must equal tarball_sha256
```

## Rebuilding and comparing

```sh
make kernel rootfs packages image dvd publish
git status --short artifacts/
```

The kernel stage is not bit-for-bit reproducible across different compiler
versions: `kernel-build.txt` records the compiler used, so a digest change with
a different `gcc` is expected, while a digest change with the same compiler is
not. BusyBox, musl and the package archives are deterministic for a given
toolchain.

## Provenance

Every committed binary traces back to a tarball in `sources/upstream/`, and the
build never downloads:

| Artifact | Built from |
| --- | --- |
| `bzImage`, modules | `linux-7.3.8.tar.xz` + `config/kernel/*` |
| `busybox-*-static` | `busybox-1.36.1.tar.bz2` + `musl-1.2.4.tar.gz` |
| `dropbear-*-static` | `dropbear-2024.86.tar.bz2` + musl |
| `recovery.cpio.gz` | BusyBox + `recovery/*` scripts in this tree |
| package archives | the same sources, staged per recipe |
| `BOOTX64.EFI` (inside the media) | `grub-2.12.tar.xz`, built by `make grub` |

`make sources` re-verifies the digests. No binary from the build host's
distribution is copied into the image.

## Reproducibility

With the pinned `SOURCE_DATE_EPOCH` in `config/build.conf`:

- BusyBox binaries are bit-identical across clean builds (verified by deleting
  the build tree and rebuilding twice).
- Package archives are bit-identical across clean builds (deterministic `tar`
  with sorted members, fixed mtime and owner, `gzip -n`).
- The recovery initramfs is bit-identical (`cpio --reproducible`, `gzip -n`).
- The kernel image is bit-identical for identical inputs and compiler:
  `KBUILD_BUILD_USER`, `KBUILD_BUILD_HOST`, `KBUILD_BUILD_VERSION` and
  `KBUILD_BUILD_TIMESTAMP` are pinned from `SOURCE_DATE_EPOCH`, which removes
  the build host, build time and build counter from the image. A different
  compiler version will still change the digest; `kernel-build.txt` records
  which one produced the committed image.

Verified by cloning the repository into an empty directory and running
`make all`: every committed binary artifact — `bzImage`, the module tarball,
`System.map.xz`, `busybox`, `dropbear`, the initramfs and all six package
archives — came out byte-identical.

Three generated metadata files do differ, because they record when the build
ran: `kernel-build.txt` (`built=`), and therefore `SHA256SUMS` and
`INVENTORY.txt`. Everything they describe is identical.

The two media images are **not** bit-reproducible: the ext4 filesystem and the
GRUB EFI binary carry build-time metadata of their own. Their contents are
reproducible; their bytes are not, yet.

## Booting what is committed

The committed kernel and initramfs are directly bootable without building
anything:

```sh
qemu-system-x86_64 -m 1024 \
  -kernel artifacts/kernel/7.3.8-aether/bzImage \
  -initrd artifacts/initramfs/x86_64/recovery.cpio.gz \
  -append "rdinit=/recovery/init console=ttyS0" \
  -display none -serial stdio
```

That drops into the same recovery console the DVD starts.
