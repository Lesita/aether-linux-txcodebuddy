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

## Installation media catalogue

The installation DVD carries an optional software catalogue in addition to the
minimal OS packages. Every catalogue package is `included`: it lives in the DVD
pool, is not pre-installed into the OS image, and is installed on demand from
recovery menu option **9**.

| Group | Packages | Class |
| --- | --- | --- |
| KDE desktop | `kde-frameworks`, `kde-plasma`, `kde-gear`, `sddm` | `included` |
| PKI | `aether-pki` (OpenSSL, GnuTLS, p11-kit) | `included` |
| Smart cards | `aether-smartcard` (pcsc-lite, CCID, OpenSC) | `included` |
| Secure Boot | `aether-secureboot` (sbsigntool, efitools, mokutil) | `included` |
| Endpoint/MDM | `aether-mdm` (osquery, Fleet `fleetd`) | `included` |
| Windows-compatible CLI | `aether-wintools` (`win` front end) | `included` |

Install one after mounting the installed OS:

```sh
installer.sh install kde-plasma
installer.sh install aether-secureboot
```

KDE and the security toolkits are large source builds. Their recipes expect
Qt 6, a C/C++ toolchain, `meson`/`ninja`, `gnu-efi` (for efitools) and Go (for
`fleetd`) in the build environment. Versions are pinned in
`config/packages.conf`; update them together with the recipe component lists.
See [windows-compat.md](windows-compat.md) for the command map provided by
`aether-wintools`.

## BusyBox applets used

`tar`, `rm`, `cp`, `grep`, `awk`, `sed`, `mkdir` and `find` are added to
`RECOVERY_APPLETS` in `config/arch/x86_64-efi.conf` so the installer works in the
initramfs without external tools.
