# Aether Linux

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

> **打造底層，掌握整個技術堆疊。**

Aether Linux 是一個從零開始打造的 Linux 發行版專案。目標是產生一個小巧、
易於理解、完全可重現的作業系統映像檔，所有內容直接由原始碼建置，
不依賴任何未經驗證的二進位套件。

## 專案目標

- **可重現建置** — 相同的輸入永遠產生相同的映像檔。
- **精簡且易讀** — 映像檔中的每個元件都有已知的來源。
- **教育性** — 建置流程從頭到尾都有文件說明，而且易於動手修改。
- **自我建置** — 完成 bootstrap 之後，Aether 可以重新建置自己。

## 專案現況

**第一階段 — x86-64 UEFI 開機路徑。** 本專案會組裝一個 GPT 磁碟映像檔，
內含 EFI 系統分割區、GRUB EFI 開機載入器、核心與精簡的 ext4 根檔案系統。
救援用 initramfs 提供管理主控台，包含系統資訊、掛載／chroot 工具與套件管理。
套件分為三種類型：`included`（僅存在於 DVD）、`provisioned`（DVD 加上
作業系統映像檔）以及 `persistent`（此外還禁止安裝程式移除）。安裝 DVD 另外提供選用的
KDE Plasma 桌面、PKI／智慧卡／Secure Boot／MDM 工具組，以及
Windows 相容的 `win` 命令列套件。專案提供 QEMU/OVMF 冒煙測試。bootstrap 工具鏈目前仍只是骨架。請參閱
[docs/x86_64-efi.md](docs/x86_64-efi.md)、[docs/packages.md](docs/packages.md)
與 [docs/recovery.md](docs/recovery.md)。

## 儲存庫結構

| 路徑 | 用途 |
| --- | --- |
| `bootstrap/` | 建置主機端工具與初始交叉編譯工具鏈。 |
| `kernel/` | 核心原始碼、版本鎖定、修補檔與 defconfig。 |
| `packages/` | 套件配方、套件清單與執行期安裝程式。 |
| `rootfs/` | 暫存的目標根檔案系統。 |
| `scripts/` | 建置流程編排共用的 shell 輔助函式。 |
| `boot/` | GRUB EFI／傳統 BIOS 設定與 EFI 備援路徑說明。 |
| `recovery/` | initramfs 管理主控台：選單、系統資訊、掛載／chroot 工具。 |
| `config/` | 全域建置設定、套件清單、核心 defconfig 與 `arch/` 目標設定。 |
| `tools/` | 建置時使用的 host 端工具程式。 |
| `output/` | 產生的構件（不納入版本控制）。 |
| `tests/` | 映像檔開機與回歸測試。 |
| `docs/` | 架構與建置文件（含繁體中文版本索引）。 |

## 快速開始

```sh
cp config/build.conf.example config/build.conf
make help
make bootstrap     # 建置 host 端工具鏈
make rootfs        # 建置基礎根檔案系統
make packages      # 建立套件封存檔，並將 provisioned/persistent 安裝到 rootfs
make kernel        # 建置核心
make image         # 組裝可開機映像檔（含安裝 DVD）
make image-x86_64-efi   # GPT + EFI 系統分割區磁碟映像檔
make test-x86_64-efi    # 使用 QEMU 與 OVMF 開機測試
```

開機流程請見 [docs/x86_64-efi.md](docs/x86_64-efi.md)，套件類型與安裝程式
規則請見 [docs/packages.md](docs/packages.md)，完整步驟請見
[docs/build-guide.md](docs/build-guide.md)，設計決策請見
[docs/architecture.md](docs/architecture.md)。文件語言政策與索引請見
[docs/README.md](docs/README.md)。

## 授權

建置腳本與設定檔依照 [LICENSE](LICENSE) 中的條款發布。各上游元件
（核心、工具鏈、使用者空間）保留各自的授權。
