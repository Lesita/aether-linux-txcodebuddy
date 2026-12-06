# 架構

> 語言：[English](architecture.md) | 繁體中文（臺灣，國語）

Aether Linux 採用經典的階段式、從零開始建置流程。每個階段只使用前一階段
的產出，因此依賴關係清楚，結果也能重現。

```
host toolchain  ->  cross toolchain  ->  kernel  ->  rootfs  ->  image
   (bootstrap/)       (bootstrap/)      (kernel/)    (packages/   (boot/
                                                     + rootfs/)    output/)
```

## 各階段

1. **Bootstrap（前置準備）** — 建置一款能在建置主機上執行、但目標為
   `TARGET_TRIPLE` 的交叉編譯器。這樣一來，建置結果不會受到主機上剛好安裝了
   哪套工具鏈的影響。
2. **核心（Kernel）** — 取得鎖定版本的 Linux 原始碼，套用
   `kernel/patches/` 中的修補檔，然後使用 `config/kernel/aether_defconfig`
   進行建置。
3. **根檔案系統（Root filesystem）** — 依照依賴順序，把
   `config/packages.conf` 中的每個套件建置到 `rootfs/` 底下的暫存目錄。
4. **映像檔（Image）** — 把核心與根檔案系統安裝到檔案系統映像檔，加入
   `boot/` 中的開機載入器設定，最後把成果輸出到 `output/`。

## 設計決策

- **原始碼優先。** 不信任任何預先建置好的二進位檔；所有東西都從鎖定版本
  的原始碼在本機編譯。
- **版本鎖定。** 所有版本都放在 `config/` 中，升級時容易審查差異。
- **可重現性。** 建置使用 `SOURCE_DATE_EPOCH` 與穩定的檔案排序。
- **先暫存再安裝。** `rootfs/` 只是一般的目錄樹，在封裝成映像檔之前
  方便檢查內容。

## x86-64 UEFI 目標

當 `TARGET_ARCH=x86_64` 時，最後一個階段會產生原始 GPT 磁碟，而不是 ISO。
映像檔內含固定配置的 EFI 系統分割區（FAT32，類型 `EF00`）與 ext4 根分割區
（類型 `8300`），兩者都以穩定的 GPT PARTUUID 定址。GRUB 會被打包成獨立的
`x86_64-efi` 應用程式，放在韌體的備援路徑 `EFI/BOOT/BOOTX64.EFI`，
因此不需要額外登錄 NVRAM 開機項目。

核心設定啟用 `EFI`、`EFI_STUB`、`EFI_PARTITION`、`VFAT_FS`、`EXT4_FS`、
`DEVTMPFS`、virtio-blk 與 8250 序列主控台。根檔案系統附有精簡的 `/init`，
它會掛載核心虛擬檔案系統，並在 `tty1` 與 `ttyS0` 上啟動 getty。
完整細節請見 [x86_64-efi.md](x86_64-efi.md)。

本文件會隨著各階段的實作持續補充。
