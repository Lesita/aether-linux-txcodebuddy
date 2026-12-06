# Build scripts
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

- `build.sh` — stage dispatcher invoked by the top-level `Makefile`.
- `lib/common.sh` — shared paths, config loading, and logging helpers.
- `packages.sh` — package archives, installation, manifest, verification and
  DVD staging.
- `arch/x86_64-efi/` — x86-64 UEFI image and recovery initramfs assemblers.

Add new per-stage implementations here and wire them into the `case` block in
`build.sh`.
