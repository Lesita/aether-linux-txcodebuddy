# Boot configuration
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Bootloader and imaging assets used by the `image` stage.

- `isolinux/` — ISOLINUX configuration for bootable ISO images (directory kept).
- `grub/` — GRUB configuration for disk and EFI images.
- `efi/` — notes on the EFI fallback application path.

The x86-64 UEFI path now has real configuration under `grub/` and `efi/`;
the ISOLINUX directory remains a layout placeholder. See
[docs/x86_64-efi.md](../docs/x86_64-efi.md) for the full boot path.
