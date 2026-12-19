# artifacts/
> 語言：[English](README.md) | 繁體中文（臺灣，國語）

提交進版本控制建置產出：核心、靜態 userland、救援 initramfs、套件池與安裝 ISO。
這些是發行版本體，而不是「如何做一個發行版」的配方。

| 目錄 | 內容 |
| --- | --- |
| `kernel/<release>/` | `bzImage`、`System.map.xz`、解析後設定、模組樹、建置履歷 |
| `userland/x86_64/` | 靜態 `busybox` 與 `dropbear` 執行檔 |
| `initramfs/x86_64/` | `recovery.cpio.gz` |
| `packages/x86_64/` | 套件池與 `manifest.txt` |
| `iso/x86_64/` | 可開機安裝 DVD：`aether-0.1.0-dev-x86_64-dvd.iso` |

以 `sha256sum -c SHA256SUMS` 驗證。以 `make all`（或
`make kernel rootfs packages image dvd publish`）重建並比對 `SHA256SUMS`。

只有 512 MiB 磁碟映像屬於 release 附件而非儲存庫內容——原因與「如何開機已提交的
內容」請見 [../docs/artifacts.zh-TW.md](../docs/artifacts.zh-TW.md)。
