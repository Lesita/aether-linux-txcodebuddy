# 內附原始碼
> 語言：[English](README.md) | 繁體中文（臺灣，國語）

發行版中每一行程式碼的來源都在這裡。建置過程不下載任何東西：`scripts/` 只讀取
`sources/upstream/`，比對 `sources/SHA256SUMS` 的摘要，然後編譯。

## 內附的原始碼

| Tarball | 版本 | 大小 | 產出 | 儲存方式 |
| --- | --- | --- | --- | --- |
| `linux-7.3.8.tar.xz` | 7.3.8 | 155 MiB | kernel `bzImage`、32 個模組、UAPI 標頭 | **Git LFS** |
| `musl-1.2.4.tar.gz` | 1.2.4 | 1.1 MiB | libc、`musl-gcc` 工具鏈 | 一般 blob |
| `busybox-1.36.1.tar.bz2` | 1.36.1 | 2.4 MiB | userland（`/bin`、`/sbin`） | 一般 blob |
| `dropbear-2024.86.tar.bz2` | 2024.86 | 2.1 MiB | SSH 伺服器與客戶端 | 一般 blob |
| `grub-2.12.tar.xz` | 2.12 | 6.1 MiB | ESP 與 DVD 上的 EFI 開機載入器 | 一般 blob |
| `sha256sums.asc` | — | 19 KiB | kernel.org 公布的摘要清單，用於交叉比對 | 一般 blob |

kernel tarball 為 155 MiB，超過 GitHub 單檔 100 MiB 限制，因此透過 Git LFS 儲存
（`.gitattributes`）。未安裝 LFS 的 clone 仍可建置 userland，但無法建置 kernel。

合計 168 MiB 上游原始碼，全部以 SHA-256 鎖定於 `sources/SHA256SUMS`。

## 驗證

```sh
make sources      # 或 ./scripts/verify-sources.sh
```

每個 tarball 印出一行；若有檔案遺失、被修改，或存在未鎖定摘要的檔案，即失敗。

## 新增或更新原始碼

1. 把 tarball 放進 `sources/upstream/`。
2. 加入摘要：`sha256sum sources/upstream/<file> >> sources/SHA256SUMS`
   （維持依檔名排序）。
3. 配方改用 `source_tarball "<file>"`，檔案不存在時會直接報錯。
4. 執行 `make sources` 後重新建置。

`sources/` 除了 `sources/upstream/` 與 `sources/SHA256SUMS` 之外都被忽略；
解開的原始碼樹放在 tarball 旁，但永不提交。

## 不在此處的項目

宿主工具鏈——`gcc`、`binutils`、`make`、`gzip`、`xz`、`cpio`、`xorriso`、
`mtools`、`sgdisk`——不屬於作業系統，因此不內附。Aether Linux 是由這些工具
*建置*出來的，這與所有發行版的 bootstrap 方式相同。映像*內部*執行的東西
（kernel、libc、userland、SSH、開機載入器）只來自上述 tarball，別無其他來源。
