# Vendored sources
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Every line of code that ends up in the distribution is here. The build does not
download anything: `scripts/` only reads `sources/upstream/`, verifies the
digest against `sources/SHA256SUMS`, and compiles.

## What is vendored

| Tarball | Version | Size | Builds | Storage |
| --- | --- | --- | --- | --- |
| `linux-7.3.8.tar.xz` | 7.3.8 | 155 MiB | kernel `bzImage`, 32 modules, UAPI headers | **Git LFS** |
| `musl-1.2.4.tar.gz` | 1.2.4 | 1.1 MiB | libc, `musl-gcc` toolchain | plain blob |
| `busybox-1.36.1.tar.bz2` | 1.36.1 | 2.4 MiB | the userland (`/bin`, `/sbin`) | plain blob |
| `dropbear-2024.86.tar.bz2` | 2024.86 | 2.1 MiB | SSH server and client | plain blob |
| `grub-2.12.tar.xz` | 2.12 | 6.1 MiB | the EFI bootloader on the ESP and DVD | plain blob |
| `sha256sums.asc` | — | 19 KiB | kernel.org's published digest list, for cross-checking | plain blob |

The kernel tarball is 155 MiB, above GitHub's 100 MiB per-file limit, so it is
stored through Git LFS (`.gitattributes`). A clone without LFS still builds the
userland, but not the kernel.

Total: 168 MiB of upstream source, pinned by SHA-256 in `sources/SHA256SUMS`.

## Verify

```sh
make sources      # or ./scripts/verify-sources.sh
```

Prints one line per tarball and fails if a file is missing, modified, or present
without a pinned digest.

## Adding or updating a source

1. Drop the tarball into `sources/upstream/`.
2. Add its digest: `sha256sum sources/upstream/<file> >> sources/SHA256SUMS`
   (keep the file sorted by name).
3. Point the recipe at it with `source_tarball "<file>"`, which fails loudly if
   the file is absent.
4. Run `make sources` and rebuild.

`sources/` itself is ignored except `sources/upstream/` and `sources/SHA256SUMS`;
extracted trees live next to the tarballs but are never committed.

## What is not here

The host toolchain — `gcc`, `binutils`, `make`, `gzip`, `xz`, `cpio`, `xorriso`,
`mtools`, `sgdisk` — is not part of the OS and is not vendored. Aether Linux is
built *by* those tools, the same way every distribution bootstraps. What runs
*inside* the image (kernel, libc, userland, SSH, bootloader) comes from the
tarballs above and nothing else.
