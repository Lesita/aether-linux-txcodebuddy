# EFI 開機配置

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

Aether Linux 透過 **EFI 應用程式備援路徑**在標準 x86-64 UEFI 韌體上開機：

```
EFI/BOOT/BOOTX64.EFI
```

大多數韌體在沒有登錄專用開機項目時會自動載入這個路徑，因此磁碟映像檔
在全新機器上不必先執行 `efibootmgr` 就能使用。

## 與傳統 BIOS 的差異

- 沒有 MBR、沒有 BIOS 開機分割區，也不使用 `isolinux/` 階段。
- 磁碟使用 **GPT** 分割表，內含 **EFI 系統分割區**（類型 `EF00`，
  FAT32）與 ext4 根分割區（類型 `8300`）。
- 開機載入器是原生 PE/COFF EFI 應用程式（`x86_64-efi`），由
  `grub-mkimage` 搭配 `../grub/embed.cfg` 的極小嵌入設定建置。
- 核心以 `CONFIG_EFI_STUB=y` 建置，因此若不想使用開機載入器，也可以
  直接登錄為 UEFI 開機項目。做法是將 `vmlinuz` 複製到
  `EFI/BOOT/BOOTX64.EFI`（取代 GRUB 執行檔），並用 `CONFIG_CMDLINE`
  嵌入根分割區參數。

## 映像檔組裝程式產生的檔案

| ESP 路徑 | 來源 | 用途 |
| --- | --- | --- |
| `EFI/BOOT/BOOTX64.EFI` | `grub-mkimage` + `boot/grub/embed.cfg` | 韌體進入點 |
| `EFI/AETHER/grub.cfg` | `boot/grub/grub.cfg` | 開機選單 |
| `EFI/AETHER/vmlinuz` | 建置完成的核心映像檔 | Linux 核心 |

完整流程請見 [docs/x86_64-efi.md](../../docs/x86_64-efi.md)。
