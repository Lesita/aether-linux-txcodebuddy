# artifacts/
> 語言：[English](README.md) | 繁體中文（臺灣，國語）

提交進版本控制建置產出：核心、靜態 userland、救援 initramfs 與套件池。這些是
發行版本體，而不是「如何做一個發行版」的配方。

| 目錄 | 內容 |
| --- | --- |
| `kernel/<release>/` | `bzImage`、`System.map.xz`、解析後設定、模組樹、建置履歷 |
| `userland/x86_64/` | 靜態 `busybox` 與 `dropbear` 執行檔 |
| `initramfs/x86_64/` | `recovery.cpio.gz` |
| `packages/x86_64/` | 套件池與 `manifest.txt` |

以 `sha256sum -c SHA256SUMS` 驗證。以 `make all`（或
`make kernel rootfs packages publish`）重建並比對 `SHA256SUMS`。

磁碟映像與 DVD 是 release 附件，不屬於儲存庫內容——原因與「如何開機已提交的
內容」請見 [../docs/artifacts.zh-TW.md](../docs/artifacts.zh-TW.md)。
