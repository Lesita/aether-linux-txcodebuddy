# 建置腳本

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

- `build.sh` — 由最上層 `Makefile` 呼叫的階段調度程式。
- `lib/common.sh` — 共用的路徑、設定載入與日誌記錄輔助函式。
- `packages.sh` — 套件封存、安裝、清單產生、驗證與 DVD 暫存流程。
- `arch/x86_64-efi/` — x86-64 UEFI 映像檔與救援 initramfs 的組裝腳本。

新增的階段實作放在此處，並接入 `build.sh` 的 `case` 區塊。
