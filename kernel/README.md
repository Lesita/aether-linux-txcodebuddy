# Kernel
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Kernel version pin, patches and configuration for the shipped kernel.

## Current pin

| Item | Value |
| --- | --- |
| Version | `7.3.8` (current stable on kernel.org) |
| Release string | `7.3.8-aether` |
| Source | `https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.8.tar.xz` |
| Source SHA-256 | `92e118f37ec9971bb20f91144cc5907fac4af7899f60109681ce2462e0e22eec` |
| Config | `config/kernel/x86_64_efi_defconfig` + `x86_64_efi_lean.fragment` |
| Result | `bzImage` 9.6 MiB, 32 modules, `System.map` 6.1 MiB |

The pin lives in `config/build.conf` (`KERNEL_VERSION`, `KERNEL_URL`). The
build verifies the tarball against kernel.org's `sha256sums.asc` and records
the digest in `artifacts/kernel/<release>/kernel-build.txt`.

## Configuration

- `config/kernel/x86_64_efi_defconfig` — what the distribution needs: UEFI stub,
  GPT, FAT/ext4/squashfs/ISO9660, virtio, serial console, fbdev console.
- `config/kernel/x86_64_efi_lean.fragment` — applied on top: drops DRM, sound,
  media, wireless, staging and the exotic buses so the shipped kernel stays
  small enough to commit.

`make kernel` seeds from the upstream `x86_64_defconfig` only on a fresh tree,
then merges both files with `scripts/kconfig/merge_config.sh`, so an existing
tree is not clobbered on every build.

## Patches

`patches/` is empty. Linux 7.3.8 builds and boots unmodified on the supported
hardware set; patches go here when that stops being true, applied in filename
order before the build.

## Known upstream friction

BusyBox 1.36.1's `tc` applet does not compile against the Linux 7.x UAPI
headers: the kernel removed the CBQ classifier structures the applet uses.
`packages/core/busybox.sh` disables that applet instead of shipping stale
headers. Traffic control is not part of the base userland.

## Build output

The build writes to `output/x86_64/` and `make publish` copies the result into
`artifacts/kernel/<release>/`. See [../docs/artifacts.md](../docs/artifacts.md).
