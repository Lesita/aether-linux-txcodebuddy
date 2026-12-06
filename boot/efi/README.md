# EFI boot layout
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Aether Linux boots on standard x86-64 UEFI firmware through the **fallback EFI
application path**:

```
EFI/BOOT/BOOTX64.EFI
```

Most firmwares load this path automatically when no dedicated boot entry is
registered, so the disk image works on a fresh machine without running
`efibootmgr` first.

## Differences from legacy BIOS

- No MBR, no BIOS boot partition, no `isolinux/` stage.
- The disk uses a **GPT** label with an **EFI System Partition** (type `EF00`,
  FAT32) and an ext4 root partition (type `8300`).
- The bootloader is a native PE/COFF EFI application (`x86_64-efi`), built with
  `grub-mkimage` and a minimal embedded config from `../grub/embed.cfg`.
- The kernel is compiled with `CONFIG_EFI_STUB=y`, so it can also be registered
  directly as a UEFI boot entry if you do not want a bootloader. To do that,
  copy `vmlinuz` to `EFI/BOOT/BOOTX64.EFI` instead of the GRUB binary and embed
  the root command line with `CONFIG_CMDLINE`.

## Files produced by the image assembler

| ESP path | Source | Purpose |
| --- | --- | --- |
| `EFI/BOOT/BOOTX64.EFI` | `grub-mkimage` + `boot/grub/embed.cfg` | Firmwareentry point |
| `EFI/AETHER/grub.cfg` | `boot/grub/grub.cfg` | Boot menu |
| `EFI/AETHER/vmlinuz` | built kernel image | Linux kernel |

See [docs/x86_64-efi.md](../../docs/x86_64-efi.md) for the full process.
