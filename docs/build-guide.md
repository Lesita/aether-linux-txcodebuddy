# Build guide

> Status: Phase 1. The x86-64 UEFI image and recovery stages are implemented;
> the bootstrap toolchain and package-build stages still print placeholders.

## Prerequisites

A Debian/Ubuntu-style host with: `build-essential`, `bison`, `flex`, `libncurses-dev`,
`xz-utils`, `wget`, `git`, and `dosfstools`.

## Configuration

```sh
cp config/build.conf.example config/build.conf
$EDITOR config/build.conf
```

Set `TARGET_ARCH`, kernel version, and package versions to taste. Committing a
`build.conf` is optional — it is gitignored by design so local tweaks stay local.

## Kernel version policy

`KERNEL_VERSION` tracks the latest release on kernel.org's **stable** channel,
currently **7.3.7** (2026-11-30). `KERNEL_URL` must match its major series
(`v7.x`). Check <https://www.kernel.org/> before a build and update both values
together when a new stable release appears. Do not use `-rc` mainline snapshots
for images intended to be safe.

Download both the tarball and its `.sign` file and verify the signature before
building:

```sh
wget "$KERNEL_URL/linux-$KERNEL_VERSION.tar.xz"
wget "$KERNEL_URL/linux-$KERNEL_VERSION.tar.sign"
xz -dc "linux-$KERNEL_VERSION.tar.xz" | gpg --verify "linux-$KERNEL_VERSION.tar.sign" -
```

After changing versions, refresh the defconfig against the new source with
`make olddefconfig` so renamed or removed options are resolved before saving
`config/kernel/x86_64_efi_defconfig`.

## Building

```sh
make bootstrap   # cross toolchain
make kernel      # Linux kernel
make rootfs      # base userland
make image       # final bootable artifact in output/
make test        # boot / smoke tests
```

For the x86-64 UEFI image specifically:

```sh
make image-x86_64-efi
make test-x86_64-efi   # QEMU + OVMF serial-console smoke test
```

See [x86_64-efi.md](x86_64-efi.md) for the disk layout, firmware requirements,
and instructions for writing the image to real hardware. The recovery initramfs
built by `make image-x86_64-efi` is documented in [recovery.md](recovery.md).

Alternatively call the driver directly: `scripts/build.sh <stage>`.

## Adding a package

1. Add a recipe under `packages/core/` (or a new tier directory).
2. Add a line to `config/packages.conf` with `name|version|url|recipe`.
3. Add the package to the appropriate stage in `scripts/build.sh`.

## Troubleshooting

All stages source `scripts/lib/common.sh`, so `log`, `warn`, and `die` behave
consistently. Run a single stage with `bash -x scripts/build.sh <stage>` for a
trace.
