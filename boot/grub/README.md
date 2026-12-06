# GRUB configuration
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

`grub.cfg` is the menu installed to `EFI/AETHER/grub.cfg` on the ESP. It is a
normal GRUB config, so comments are fine.

`embed.cfg` is passed to `grub-mkimage -c` and is executed during GRUB's early
boot stage. Keep it free of comments: the early parser reports `#` lines as
`Unknown command`. It finds the ESP by its FAT32 label (`AETHER-EFI`, defined
in `config/arch/x86_64-efi.conf`), sets the module/config prefix, and loads the
menu from `EFI/AETHER/grub.cfg`. Update it whenever that label changes.

The menu itself has two top-level entries: `Aether Linux` (default boot) and
`Aether Linux (Recovery)`, a submenu. The recovery submenu boots a separate
initramfs with `rdinit=/recovery/init`; see `docs/recovery.md` for the
management menu it provides. It also offers **Reboot into UEFI firmware setup**,
which uses GRUB's `fwsetup` command from the `efifwsetup` module. Keep that
module in `GRUB_MODULES` in `config/arch/x86_64-efi.conf`.
