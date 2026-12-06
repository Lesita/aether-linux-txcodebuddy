# Tests
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Image verification and regression tests.

## Current coverage

- `x86_64-efi/boot-test.sh` — boots the raw image with OVMF and waits for the
  Aether banner or a login prompt on the serial console.
- `packages/test-package-types.sh` — checks all three package classes, what is
  installed into the OS image, installer lock enforcement and DVD staging.
  It runs without a toolchain or network access.

```sh
make test-x86_64-efi
tests/packages/test-package-types.sh
```

## Planned coverage

- verify expected files in the rootfs,
- check that `SOURCE_DATE_EPOCH` produces byte-identical rebuilds.
