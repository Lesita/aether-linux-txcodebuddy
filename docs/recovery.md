# Aether Linux Recovery Console
> Language: English | [繁體中文（臺灣）](recovery.zh-TW.md)

The recovery console is a minimal, self-contained Linux environment booted from
an initramfs. It does not depend on the installed root filesystem, so it remains
available when the installed OS is damaged or cannot boot.

## How it boots

The GRUB submenu entry **Aether Linux Recovery (management console)** loads the
same kernel with:

```
linux   /EFI/AETHER/vmlinuz ro console=tty0 console=ttyS0,115200 rdinit=/recovery/init
initrd  /EFI/AETHER/recovery.cpio.gz
```

The initramfs contains a static BusyBox binary, the applet symlinks needed by the
scripts, and the files under `recovery/`. `rdinit=/recovery/init` starts the
recovery init instead of the installed OS's `/init`.

## Main menu

| Option | Action |
| --- | --- |
| 1 | Show system information (nested menu) |
| 2 | Mount the installed Aether OS at `/mnt/aether` |
| 3 | Unmount the installed Aether OS |
| 4 | Open a shell inside the installed OS (`chroot`) |
| 5 | Open a plain recovery shell |
| 6 | Reboot |
| 7 | Power off |
| 8 | Reboot into the UEFI firmware setup utility |
| 9 | Manage software packages (`included`, `provisioned`, `persistent`) |
| 0 | Restart the menu |

### Firmware setup reboot

Option 8 runs `recovery/firmware.sh`. On a UEFI boot it sets the
`EFI_OS_INDICATIONS_BOOT_TO_FW_UI` bit (bit 0) in the `OsIndications` variable
under `/sys/firmware/efi/efivars/`, then reboots. Most x86-64 UEFI firmware
responds by entering its setup utility. If the variable is read-only or the
firmware ignores the indication, the script reports the failure and returns to
the menu; the firmware's own boot menu can still be used.

A GRUB submenu entry, **Reboot into UEFI firmware setup**, invokes GRUB's
standard `fwsetup` command (module `efifwsetup`) for the same purpose before the
OS starts.

## Package management

Option 9 opens `recovery/packages.sh`, a submenu backed by
`packages/installer.sh`. It can list the packages on the DVD, install one into
the mounted OS, remove one, and verify that persistent packages are still
present. Install and remove require the installed OS to be mounted first
(main menu option 2).

The installer reads `EFI/AETHER/packages/manifest.txt` from the DVD and refuses
to remove any package whose `locked` field is `yes`:

```
error: 'busybox' is a persistent package and cannot be removed by the installer.
```

Included packages are not pre-installed; they can be selected with **Install a
package** after the OS is mounted. Provisioned and persistent packages are
already installed in the OS image. The DVD catalogue includes the optional KDE
Plasma desktop, PKI, smart-card, Secure Boot and MDM toolkits, and the
Windows-compatible `win` suite. The full class definitions and manifest format
are documented in [packages.md](packages.md).

## System information tabs

Option 1 opens `recovery/tabs.sh`, a full-screen tabbed view. The selected tab
is shown in brackets, and the **Left** and **Right** arrow keys switch tabs
immediately — no Enter is required. `h` and `l` work as fallbacks on terminals
that do not send arrow-key sequences, and `q` returns to the main menu. The
tabs wrap around at either end.

Tabs, in order:

| Tab | Contents |
| --- | --- |
| **All** | Full report combining every section |
| **CPU** | Model, processor count, architecture, feature flags |
| **Mem** | `MemTotal`, `MemFree`, `MemAvailable`, buffers, cache, swap |
| **PCI** | Bus addresses, vendor/device/class IDs from sysfs |
| **USB** | Vendor/product IDs, manufacturer and product names |
| **I2C** | Sysfs device names and `/dev/i2c-*` nodes |
| **Disk** | Block devices, sizes, partitions, `fdisk -l` |
| **Net** | Interface names and MAC addresses, `ifconfig -a` |
| **FW** | UEFI mode/bitness, DMI vendor/product/BIOS version |
| **IRQ** | `/proc/interrupts` and loaded modules |
| **Kern** | `uname -a`, uptime, `dmesg` tail |

The tab bar is rendered directly by the recovery shell. Input is read in
non-canonical, no-echo mode with BusyBox `stty` and `dd`, so `ESC [ C` and
`ESC [ D` (and `ESC O C/D`) are recognized as arrow keys. Terminal settings are
restored with `stty sane` on exit.

PCI, USB and I2C data come from sysfs, so no userspace tools such as `lspci` are
needed inside the initramfs. I2C enumeration requires `CONFIG_I2C=y` in
`config/kernel/x86_64_efi_defconfig`.

## Mounting the installed OS

Option 2 looks for a filesystem labelled `AETHER-ROOT` with BusyBox `findfs`,
mounts it as ext4 at `/mnt/aether`, then mounts the ESP labelled `AETHER-EFI` at
`/mnt/aether/boot/efi`. Option 4 bind-mounts `/dev` and mounts `/proc` and `/sys`
inside the target before entering `chroot /mnt/aether /bin/sh`.

These labels are defined in `config/arch/x86_64-efi.conf` (`ROOT_LABEL` and
`ESP_LABEL`). If you rename them, update `recovery/mount.sh` too.

## Building and using it

```sh
cp config/build.conf.example config/build.conf
make rootfs                       # installs static BusyBox into rootfs/bin/
make image-x86_64-efi             # also builds recovery.cpio.gz into the ESP
make test-x86_64-efi              # QEMU/OVMF smoke test
```

The initramfs is built by `scripts/arch/x86_64-efi/make-recovery-initramfs.sh`.
It requires `cpio`, `gzip` and the static BusyBox at `rootfs/bin/busybox`.
File ordering is sorted and gzip timestamps are disabled to keep builds
reproducible.

## Adding more management tasks

Add entries to `recovery/menu.sh`. Put reusable logic in a new script under
`recovery/`, add its filename to the copy list in `make-recovery-initramfs.sh`,
and add any new BusyBox applet names to `RECOVERY_APPLETS` in
`config/arch/x86_64-efi.conf`. No kernel or image-layout change is needed for
menu-only additions.
