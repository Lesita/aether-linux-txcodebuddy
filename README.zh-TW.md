# Aether Linux

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

> **打造底層，掌握整個技術堆疊。**

Aether Linux 是從零開始打造的 Linux 發行版。它不是「會幫你安裝某個發行版」的
腳本集合：本儲存庫直接承載發行版本體——編譯完成的 kernel、編譯完成的靜態
userland、真實的套件壓縮檔，以及救援用 initramfs——外加產出這些東西的建置系統。

## 專案目標

- **可重現建置** — 相同的輸入永遠產生相同的映像檔。
- **精簡且易讀** — 映像檔中的每個元件都有已知的來源。
- **教育性** — 建置流程從頭到尾都有文件說明，而且易於動手修改。
- **自我託管** — 完成 bootstrap 之後，Aether 能重建自己。

## 專案狀態

**Phase 2 — 發行版已可開機。** GPT/UEFI 磁碟映像與 UEFI 安裝 DVD 皆由原始碼建置，
並已在 QEMU + OVMF 中驗證：

```
Linux aether 7.3.8-aether #2 SMP PREEMPT_DYNAMIC x86_64 GNU/Linux
aether login: root
~ # aether-release
Aether Linux 0.1.0-dev (aether)
~ # aether-pkg
NAME             VERSION    TYPE
aether-utils     0.1.0      provisioned
busybox          1.36.1     persistent
dropbear         2024.86    provisioned
musl             1.2.4      persistent
~ # df -h /
/dev/root               402.3M     17.9M    353.2M   5% /
```

目前已真實存在者：

| 元件 | 版本 | 狀態 |
| --- | --- | --- |
| Linux kernel | 7.3.8 | 由 kernel.org 原始碼建置、校驗和已驗證、32 個模組 |
| musl libc | 1.2.4 | 作為系統工具鏈與執行期函式庫建置 |
| BusyBox userland | 1.36.1 | 靜態連結、400 個 applet、無動態相依 |
| Dropbear SSH | 2024.86 | 靜態連結，已 provision 進映像 |
| GRUB | 2.12 | 由內附原始碼建置；ESP 與 DVD 的 EFI 應用程式 |
| 救援主控台 | — | 由 initramfs 開機，9 項管理選單 |
| 套件池 | 6 個套件 | 真實 `.tar.gz` 壓縮檔 + manifest + 校驗和 |
| 磁碟映像 | 512 MiB | GPT、ESP（FAT32）+ ext4 根分割區，可開機到登入提示 |
| 安裝 DVD | 23 MiB | UEFI El Torito ISO，開機進入救援主控台 |

bootstrap 工具鏈、開機載入器、kernel、rootfs 與媒體組裝階段皆已實作；桌面與
安全工具組仍屬 roadmap（見 [docs/packages.zh-TW.md](docs/packages.zh-TW.md)）。

## 原始碼優先

建置所編譯的每個 tarball 都提交在 `sources/upstream/`，並以 SHA-256 鎖定於
`sources/SHA256SUMS`；建置腳本不含任何下載程式碼，原始碼遺失或被修改即失敗。
`make sources` 會驗證整棵原始碼樹。

| 原始碼 | 大小 | 產出 |
| --- | --- | --- |
| `linux-7.3.8.tar.xz` | 155 MiB（Git LFS） | kernel、模組、UAPI 標頭 |
| `musl-1.2.4.tar.gz` | 1.1 MiB | libc 與工具鏈 |
| `busybox-1.36.1.tar.bz2` | 2.4 MiB | userland |
| `dropbear-2024.86.tar.bz2` | 2.1 MiB | SSH |
| `grub-2.12.tar.xz` | 6.1 MiB | 開機載入器 |

映像中沒有任何一個二進位檔來自建置宿主機的發行版：開機載入器、kernel、libc
與所有 userspace 二進位檔都由上述 tarball 編譯而來。詳見
[sources/README.zh-TW.md](sources/README.zh-TW.md)。

## 已交付的產出物

`artifacts/` 已提交進本儲存庫，讓發行版存在於版本控制中，而非只存在於建置機器上。
`artifacts/SHA256SUMS` 與 `artifacts/INVENTORY.txt` 由 `make publish` 產生。

| 路徑 | 大小 | 內容 |
| --- | --- | --- |
| `artifacts/kernel/7.3.8-aether/` | 12.4 MiB | `bzImage`、`System.map.xz`、解析後設定、模組樹、建置履歷 |
| `artifacts/userland/x86_64/` | 2.8 MiB | 靜態 `busybox` 與 `dropbear` 執行檔 |
| `artifacts/initramfs/x86_64/` | 1.2 MiB | `recovery.cpio.gz` |
| `artifacts/packages/x86_64/` | 3.0 MiB | 套件池 + `manifest.txt` |
| `artifacts/iso/x86_64/` | 23 MiB | 安裝 DVD：`aether-0.1.0-dev-x86_64-dvd.iso` |

ISO 就是編譯完成的發行版本體，封裝成單一可開機檔案：GRUB、kernel、救援
initramfs 與套件池，由 `make dvd` 從內附原始碼組裝後提交於此。只有 512 MiB
磁碟映像不進 Git，改以 GitHub release 附件發布。詳見
[docs/artifacts.zh-TW.md](docs/artifacts.zh-TW.md)。

## 儲存庫結構

| 路徑 | 用途 |
| --- | --- |
| `artifacts/` | **已提交的建置產出**：kernel、userland、initramfs、套件池、安裝 ISO。 |
| `sources/` | **內附上游原始碼**（kernel、musl、BusyBox、Dropbear、GRUB）+ `SHA256SUMS`。 |
| `bootstrap/` | musl 工具鏈建置、上游 tarball 下載、建置目錄。 |
| `kernel/` | kernel 原始碼說明、patch 與版本鎖定。 |
| `packages/` | 套件配方、套件清單與執行期安裝器。 |
| `rootfs/` | 暫存目標根檔案系統（`/etc`、`/init`、已安裝二進位檔）。 |
| `scripts/` | 建置流程：`stages/`、`arch/x86_64-efi/`、共用函式。 |
| `boot/` | GRUB 設定：已安裝系統選單、DVD 選單、內嵌 stub。 |
| `recovery/` | initramfs 管理主控台：選單、系統資訊、掛載/chroot 工具。 |
| `config/` | 全域建置設定、套件清單、kernel defconfig 與 fragment。 |
| `tools/` | 建置用宿主端工具。 |
| `output/` | 產生的媒體檔（不納入版本控制）。 |
| `tests/` | 映像開機與回歸測試。 |
| `docs/` | 架構與建置文件。 |

## 快速開始

```sh
cp config/build.conf.example config/build.conf
make sources       # 依 SHA256SUMS 驗證內附原始碼
make bootstrap     # musl 工具鏈 + Linux UAPI 標頭
make grub          # GRUB 2.12 -> ESP 與 DVD 的 EFI 開機載入器
make rootfs        # 靜態 BusyBox userland 安裝進 rootfs/
make packages      # 產生真實套件壓縮檔；安裝 provisioned/persistent
make kernel        # Linux 7.3.8 -> output/x86_64/bzImage
make image         # 512 MiB GPT/UEFI 磁碟映像
make dvd           # 23 MiB UEFI 安裝 DVD
make publish       # 將產出複製到 artifacts/（含 ISO）
make test-x86_64-efi   # 以 QEMU + OVMF 開機，期待出現登入提示
```

`make all` 會依序執行完整流程，原始碼優先。

延伸閱讀：[docs/artifacts.zh-TW.md](docs/artifacts.zh-TW.md)（已提交的二進位檔）、
[docs/x86_64-efi.zh-TW.md](docs/x86_64-efi.zh-TW.md)（開機路徑）、
[docs/packages.zh-TW.md](docs/packages.zh-TW.md)（套件分類與安裝器規則）、
[docs/build-guide.zh-TW.md](docs/build-guide.zh-TW.md)（建置 walkthrough）、
[docs/architecture.zh-TW.md](docs/architecture.zh-TW.md)（設計決策）、
[docs/README.zh-TW.md](docs/README.zh-TW.md)（雙語文件索引）。

## 授權

建置腳本與設定依 [LICENSE](LICENSE) 條款釋出。個別上游元件（kernel、工具鏈、
userland）各自維持其授權。
