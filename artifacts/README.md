# artifacts/
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Build outputs committed to version control: the kernel, the static userland, the
recovery initramfs, the package pool and the installation ISO. These are the
distribution itself, not a recipe for one.

| Directory | Contents |
| --- | --- |
| `kernel/<release>/` | `bzImage`, `System.map.xz`, resolved config, module tree, build provenance |
| `userland/x86_64/` | static `busybox` and `dropbear` binaries |
| `initramfs/x86_64/` | `recovery.cpio.gz` |
| `packages/x86_64/` | package pool and `manifest.txt` |
| `iso/x86_64/` | the bootable installation DVD, `aether-0.1.0-dev-x86_64-dvd.iso` |

Verify with `sha256sum -c SHA256SUMS`. Rebuild with `make all` (or
`make kernel rootfs packages image dvd publish`) and compare `SHA256SUMS`.

Only the 512 MiB disk image is a release asset rather than repository content —
see [../docs/artifacts.md](../docs/artifacts.md) for why and for how to boot
what is committed here.
