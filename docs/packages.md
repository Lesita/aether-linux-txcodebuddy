# Packages and installation classes
> Language: English | [繁體中文（臺灣）](packages.zh-TW.md)

Aether Linux ships software in three classes. The class is declared once in
`config/packages.conf` and followed all the way through the image, the manifest,
and the installer.

## The three classes

| Class | On the installation DVD | In the OS image | Removable by the installer |
| --- | --- | --- | --- |
| `included` | Yes | **No** — available for installation on demand | Yes (after it is installed) |
| `provisioned` | Yes | Yes | Yes |
| `persistent` | Yes | Yes | **No — locked** |

- **Included** packages are carried in the DVD's package pool but are not
  installed into the OS image first. Use the recovery console's package menu to
  install one into the mounted OS later.
- **Provisioned** packages are carried on the DVD *and* pre-installed into the
  OS image. The installer may remove them.
- **Persistent** packages are provisioned *and* marked locked. The installer
  refuses to remove them, because the base userland depends on them. Persistent
  is therefore a stricter form of provisioned, not a third storage location.

## Declaring a package

`config/packages.conf` uses five pipe-separated fields:

```
name|version|type|source_url|build_recipe
```

Example:

```
busybox|1.36.1|persistent|https://busybox.net/downloads/busybox-1.36.1.tar.bz2|packages/core/busybox.sh
aether-utils|0.1.0|provisioned|local|packages/core/aether-utils.sh
aether-diag|0.1.0|included|local|packages/extra/aether-diag.sh
```

Types are validated while building; an unknown type or duplicate name fails the
build. Recipes receive `DESTDIR` pointing at an isolated staging directory and
must install into it. `source_url` is passed to the recipe as `PACKAGE_URL`.

## Build pipeline

`scripts/packages.sh <all|build|install|manifest|stage DIR|verify|list>`:

1. **build** — each recipe populates
   `bootstrap/build/packages/<name>-<version>/destdir`, which is archived to
   `output/packages/pool/<name>-<version>.tar.gz`. A pre-staged tree is reused
   instead of rebuilding, and an existing archive is left untouched, so the
   step is idempotent.
2. **install** — `provisioned` and `persistent` archives are extracted into the
   staging rootfs. `included` archives are explicitly skipped here.
3. **manifest** — writes `output/packages/manifest.txt`:

   ```
   # name|version|type|locked|archive|sha256|installed
   busybox|1.36.1|persistent|yes|pool/busybox-1.36.1.tar.gz|<sha256>|yes
   ```

4. **verify** — checks that every persistent package has an installed marker in
   the rootfs. Image assembly fails if one is missing.
5. **stage** — copies the manifest and all archives into the ESP directory that
   becomes the installation DVD.

`make packages` runs the first three steps. `make image` and
`make image-x86_64-efi` run the full sequence automatically.

## What lands in the image

```
EFI/AETHER/packages/
  manifest.txt                 package classes, lock flags and checksums
  pool/<name>-<version>.tar.gz every package, including included-only ones
```

The installed root filesystem additionally contains one marker per installed
package at:

```
/var/lib/aether/packages/<name>-<version>.installed
```

with `name`, `version`, `type` and `installed` fields. These markers let the
installed OS report its own packages (`aether-pkg`) and let the installer verify
persistent packages.

## Installer behaviour

`packages/installer.sh` is a BusyBox-compatible shell script shipped inside the
recovery initramfs and exposed through recovery menu option **9**.

```
installer.sh list                 # all packages, lock state and installed state
installer.sh install NAME         # install any class into AETHER_ROOT, including included
installer.sh remove NAME          # refuses persistent packages
installer.sh verify               # fails if a persistent package marker is missing
```

The manifest is auto-detected at `/EFI/AETHER/packages/manifest.txt` or under a
mounted installed OS at `/mnt/aether/boot/efi/EFI/AETHER/packages/manifest.txt`.
`AETHER_MANIFEST` and `AETHER_ROOT` override the defaults.

Removing a persistent package exits non-zero with:

```
error: 'busybox' is a persistent package and cannot be removed by the installer.
```

This is the enforcement point: the same manifest that declares the class is the
one the installer reads, so the lock cannot drift from the image contents.

## Shipped catalogue

`config/packages.conf` lists only packages that actually build in this tree.
Every entry must produce a real archive, otherwise `make packages` fails, so
the catalogue cannot drift away from what the DVD contains.

| Package | Version | Class | Archive |
| --- | --- | --- | --- |
| `musl` | 1.2.4 | `persistent` | 1.1 MiB — runtime, static libc, headers |
| `busybox` | 1.36.1 | `persistent` | 1.3 MiB — 400 applets, static |
| `dropbear` | 2024.86 | `provisioned` | 597 KiB — SSH server, client, key tools |
| `aether-utils` | 0.1.0 | `provisioned` | 640 B — `aether-release`, `aether-pkg` |
| `aether-diag` | 0.1.0 | `included` | 571 B — `aether-hwinfo` |
| `aether-wintools` | 0.1.0 | `included` | 4.7 KiB — the `win` command map |

The pool is 3.0 MiB in total and is committed under
`artifacts/packages/x86_64/` together with `manifest.txt`.

Install an `included` package after mounting the installed OS:

```sh
installer.sh install aether-wintools
installer.sh install aether-diag
```

## Roadmap: desktop and security stacks

`packages/desktop/` and `packages/security/` contain recipes for KDE Plasma,
SDDM, and PKI / smart-card / Secure Boot / MDM toolkits. They are **not** in
`config/packages.conf`, because they do not build end to end yet: they need
Qt 6, a C++ toolchain, `meson`/`ninja`, `gnu-efi` and Go in the build
environment, none of which the musl bootstrap provides today.

They were listed as shipped in an earlier revision of this document. That was
wrong: the catalogue advertised packages the DVD did not contain. A package
returns to `config/packages.conf` when its recipe builds a real archive and
`make packages` passes with it. See [windows-compat.md](windows-compat.md) for
the command map `aether-wintools` provides.

## BusyBox applets used

`tar`, `rm`, `cp`, `grep`, `awk`, `sed`, `mkdir` and `find` are added to
`RECOVERY_APPLETS` in `config/arch/x86_64-efi.conf` so the installer works in the
initramfs without external tools.
