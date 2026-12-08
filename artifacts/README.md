# artifacts/
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Build outputs committed to version control: the kernel, the static userland, the
recovery initramfs and the package pool. These are the distribution itself, not
a recipe for one.

| Directory | Contents |
| --- | --- |
| `kernel/<release>/` | `bzImage`, `System.map.xz`, resolved config, module tree, build provenance |
| `userland/x86_64/` | static `busybox` and `dropbear` binaries |
| `initramfs/x86_64/` | `recovery.cpio.gz` |
| `packages/x86_64/` | package pool and `manifest.txt` |

Verify with `sha256sum -c SHA256SUMS`. Rebuild with `make all` (or
`make kernel rootfs packages publish`) and compare `SHA256SUMS`.

The disk image and the DVD are release assets, not repository contents — see
[../docs/artifacts.md](../docs/artifacts.md) for why and for how to boot what is
committed here.
