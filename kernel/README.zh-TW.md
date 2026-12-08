# 核心

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

已交付核心的版本鎖定、修補檔與設定。

## 目前鎖定版本

| 項目 | 值 |
| --- | --- |
| 版本 | `7.3.8`（kernel.org 現行 stable） |
| 發行字串 | `7.3.8-aether` |
| 來源 | `https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.8.tar.xz` |
| 原始碼 SHA-256 | `92e118f37ec9971bb20f91144cc5907fac4af7899f60109681ce2462e0e22eec` |
| 設定 | `config/kernel/x86_64_efi_defconfig` + `x86_64_efi_lean.fragment` |
| 產出 | `bzImage` 9.6 MiB、32 個模組、`System.map` 6.1 MiB |

版本鎖定位於 `config/build.conf`（`KERNEL_VERSION`、`KERNEL_URL`）。建置時會
以 kernel.org 的 `sha256sums.asc` 驗證 tarball，並把摘要記錄在
`artifacts/kernel/<release>/kernel-build.txt`。

## 設定

- `config/kernel/x86_64_efi_defconfig` — 發行版實際需要的項目：UEFI stub、
  GPT、FAT/ext4/squashfs/ISO9660、virtio、序列埠主控台、fbdev 主控台。
- `config/kernel/x86_64_efi_lean.fragment` — 疊加其上：移除 DRM、音效、
  多媒體、無線、staging 與各種特殊匯流排，讓交付的 kernel 小到可以提交進儲存庫。

`make kernel` 只在全新的目錄樹上以官方 `x86_64_defconfig` 為基底，之後用
`scripts/kconfig/merge_config.sh` 合併上述兩個檔案，因此每次建置不會覆蓋既有設定。

## 修補檔

`patches/` 目前為空。Linux 7.3.8 在支援的硬體組合上未經修補即可建置與開機；
當情況改變時，修補檔放在此處，依檔名順序在建置前套用。

## 已知上游摩擦

BusyBox 1.36.1 的 `tc` applet 無法以 Linux 7.x UAPI 標頭編譯：核心移除了該
applet 使用的 CBQ 分類器結構。`packages/core/busybox.sh` 選擇停用該 applet，
而不是夾帶過時的標頭。流量控制不屬於基礎 userland。

## 建置產出

建置輸出到 `output/x86_64/`，`make publish` 會把結果複製到
`artifacts/kernel/<release>/`。詳見 [../docs/artifacts.zh-TW.md](../docs/artifacts.zh-TW.md)。
