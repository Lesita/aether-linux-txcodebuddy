# Packages
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Per-package build recipes. Each recipe is a shell script that downloads,
configures, builds, and installs one component into a staging directory.

| Directory | Contents |
| --- | --- |
| `core/` | Base system: musl, BusyBox, always-useful utilities |
| `net/` | Network components (Dropbear SSH) |
| `extra/` | Optional diagnostics and the Windows-compatible `win` suite |
| `desktop/` | KDE Frameworks, Plasma, Gear and SDDM |
| `security/` | PKI, smart card, Secure Boot and endpoint/MDM toolkits |
| `lib/` | Shared upstream build helpers (not a package) |

Recipes receive `DESTDIR` from `scripts/packages.sh` and must install into it.
With `DESTDIR` unset they install into `rootfs/` for the legacy direct path.

The authoritative list of packages, versions and installation classes is
`config/packages.conf`. See [docs/packages.md](../docs/packages.md) for the
`included`, `provisioned` and `persistent` classes and the installer's lock
enforcement.

`installer.sh` is the runtime package tool; it is copied into the recovery
initramfs and driven by `recovery/packages.sh`.
