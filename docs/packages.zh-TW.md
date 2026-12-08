# 套件與安裝類型

> 語言：[English](packages.md) | 繁體中文（臺灣，國語）

Aether Linux 以三種類型發布軟體。類型只在 `config/packages.conf` 宣告一次，
之後一路貫徹到映像檔、清單（manifest）與安裝程式。

## 三種類型

| 類型 | 在安裝 DVD 上 | 在作業系統映像檔中 | 安裝程式可否移除 |
| --- | --- | --- | --- |
| `included` | 是 | **否** — 可依需求再安裝 | 可以（安裝之後） |
| `provisioned` | 是 | 是 | 可以 |
| `persistent` | 是 | 是 | **否 — 已鎖定** |

- **Included（隨附）** 套件放在 DVD 的套件池中，但不會先安裝到作業系統
  映像檔。之後可透過救援主控台的套件選單，把它安裝到已掛載的系統。
- **Provisioned（預裝）** 套件同時存在於 DVD **並且**預先安裝到作業系統
  映像檔。安裝程式可以移除它們。
- **Persistent（永久）** 套件除了預裝之外還被標記為鎖定。安裝程式會拒絕
  移除，因為基礎使用者空間依賴它們。因此 persistent 是更嚴格的
  provisioned，而不是第三種儲存位置。

## 宣告套件

`config/packages.conf` 使用五個以管線字符分隔的欄位：

```
name|version|type|source_url|build_recipe
```

範例：

```
busybox|1.36.1|persistent|https://busybox.net/downloads/busybox-1.36.1.tar.bz2|packages/core/busybox.sh
aether-utils|0.1.0|provisioned|local|packages/core/aether-utils.sh
aether-diag|0.1.0|included|local|packages/extra/aether-diag.sh
```

建置時會驗證類型；未知類型或重複名稱都會導致建置失敗。配方會收到指向
隔離暫存目錄的 `DESTDIR`，並必須安裝到該目錄。`source_url` 會以
`PACKAGE_URL` 傳給配方。

## 建置流程

`scripts/packages.sh <all|build|install|manifest|stage DIR|verify|list>`：

1. **build** — 每個配方會填入
   `bootstrap/build/packages/<name>-<version>/destdir`，再封存成
   `output/packages/pool/<name>-<version>.tar.gz`。若已有暫存目錄就重複
   使用而不重新建置，既有封存檔也不會被覆蓋，因此這個步驟是冪等的。
2. **install** — `provisioned` 與 `persistent` 封存檔會解壓到暫存 rootfs；
   這裡會明確跳過 `included` 封存檔。
3. **manifest** — 寫出 `output/packages/manifest.txt`：

   ```
   # name|version|type|locked|archive|sha256|installed
   busybox|1.36.1|persistent|yes|pool/busybox-1.36.1.tar.gz|<sha256>|yes
   ```

4. **verify** — 檢查每個 persistent 套件在 rootfs 中都有安裝標記。
   若有缺漏，映像檔組裝就會失敗。
5. **stage** — 把清單與所有封存檔複製到 ESP 中成為安裝 DVD 的目錄。

`make packages` 會執行前三個步驟。`make image` 與
`make image-x86_64-efi` 會自動執行完整流程。

## 映像檔中的內容

```
EFI/AETHER/packages/
  manifest.txt                 套件類型、鎖定旗標與檢查碼
  pool/<name>-<version>.tar.gz 所有套件封存檔，包含僅隨附的套件
```

已安裝的根檔案系統另外會在下列位置為每個已安裝套件放一個標記：

```
/var/lib/aether/packages/<name>-<version>.installed
```

內容包含 `name`、`version`、`type` 與 `installed` 欄位。這些標記讓已安裝
的作業系統能回報自己的套件（`aether-pkg`），也讓安裝程式能驗證
persistent 套件。

## 安裝程式行為

`packages/installer.sh` 是一支相容 BusyBox 的 shell 腳本，隨救援 initramfs
一起提供，並由救援選單選項 **9** 操作。

```
installer.sh list                 # 列出所有套件、鎖定狀態與安裝狀態
installer.sh install NAME         # 將任何類型安裝到 AETHER_ROOT（包含 included）
installer.sh remove NAME          # 拒絕移除 persistent 套件
installer.sh verify               # persistent 標記缺漏時失敗
```

清單會自動在 `/EFI/AETHER/packages/manifest.txt`，或已掛載系統的
`/mnt/aether/boot/efi/EFI/AETHER/packages/manifest.txt` 中找到。
`AETHER_MANIFEST` 與 `AETHER_ROOT` 可以覆蓋預設值。

移除 persistent 套件會以非零狀態結束，並顯示：

```
error: 'busybox' is a persistent package and cannot be removed by the installer.
```

這就是強制執行的位置：宣告類型的清單與安裝程式讀取的是同一份，
因此鎖定狀態不會與映像檔內容產生偏差。

## 已交付的套件目錄

`config/packages.conf` 只列出在本目錄樹中真的能建置的套件。每一筆都必須
產出真實壓縮檔，否則 `make packages` 會失敗，因此目錄內容不可能與 DVD
實際內容脫節。

| 套件 | 版本 | 類型 | 壓縮檔 |
| --- | --- | --- | --- |
| `musl` | 1.2.4 | `persistent` | 1.1 MiB — 執行期、靜態 libc、標頭 |
| `busybox` | 1.36.1 | `persistent` | 1.3 MiB — 400 個 applet，靜態 |
| `dropbear` | 2024.86 | `provisioned` | 597 KiB — SSH 伺服器、客戶端、金鑰工具 |
| `aether-utils` | 0.1.0 | `provisioned` | 640 B — `aether-release`、`aether-pkg` |
| `aether-diag` | 0.1.0 | `included` | 571 B — `aether-hwinfo` |
| `aether-wintools` | 0.1.0 | `included` | 4.7 KiB — `win` 命令對照 |

套件池合計 3.0 MiB，連同 `manifest.txt` 一併提交於
`artifacts/packages/x86_64/`。

掛載已安裝的作業系統後，即可安裝 `included` 套件：

```sh
installer.sh install aether-wintools
installer.sh install aether-diag
```

## Roadmap：桌面與安全工具組

`packages/desktop/` 與 `packages/security/` 收有 KDE Plasma、SDDM，以及
PKI／智慧卡／Secure Boot／MDM 工具組的配方。它們**不在**
`config/packages.conf` 中，因為目前還無法端到端建置：需要建置環境具備
Qt 6、C++ 工具鏈、`meson`／`ninja`、`gnu-efi` 與 Go，而目前的 musl
bootstrap 並未提供。

本文件先前的修訂版把它們列為已交付，那是錯的：目錄宣稱了 DVD 實際上
不存在的套件。等配方能產出真實壓縮檔、且 `make packages` 能通過，套件才會
回到 `config/packages.conf`。`aether-wintools` 提供的命令對照表請見
[windows-compat.zh-TW.md](windows-compat.zh-TW.md)。

## 使用的 BusyBox applet

`tar`、`rm`、`cp`、`grep`、`awk`、`sed`、`mkdir` 與 `find` 已加入
`config/arch/x86_64-efi.conf` 的 `RECOVERY_APPLETS`，讓安裝程式在
initramfs 中不需要外部工具也能運作。
