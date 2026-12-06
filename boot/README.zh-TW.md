# 開機設定

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

`image` 階段使用的開機載入器與映像檔資源。

- `isolinux/` — 用於可開機 ISO 映像檔的 ISOLINUX 設定（保留目錄）。
- `grub/` — 用於磁碟與 EFI 映像檔的 GRUB 設定。
- `efi/` — EFI 備援路徑配置說明。

目前 x86-64 UEFI 路徑已由 `grub/` 與 `efi/` 提供實際設定；ISOLINUX
目錄仍只保留結構。完整說明請見
[docs/x86_64-efi.md](../docs/x86_64-efi.md)。
