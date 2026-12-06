# 建置指南

> 語言：[English](build-guide.md) | 繁體中文（臺灣，國語）

> 現況：第一階段。x86-64 UEFI 映像檔、救援主控台與套件流程均已實作；
> bootstrap 工具鏈與核心建置階段仍只印出佔位訊息。

## 必備條件

一部 Debian/Ubuntu 風格的建置主機，需安裝：`build-essential`、`bison`、
`flex`、`libncurses-dev`、`xz-utils`、`wget`、`git` 與 `dosfstools`。

## 設定

```sh
cp config/build.conf.example config/build.conf
$EDITOR config/build.conf
```

依需求設定 `TARGET_ARCH`、核心版本與套件版本。`build.conf` 是否提交到版本
控制是選擇性的；它設計上會被 gitignore，因此本機調整不會進到版本庫。

## 核心版本政策

`KERNEL_VERSION` 會跟隨 kernel.org 的 **stable（穩定）** 頻道最新版本，
目前是 **7.3.7**（2026-11-30）。`KERNEL_URL` 必須對應相同的版本系列
（`v7.x`）。建置前請檢查 <https://www.kernel.org/>，出現新的穩定版本時
請同時更新這兩個值。不要用 `-rc` 的 mainline 預覽版本製作標榜安全的映像檔。

建置前請下載原始碼壓縮檔與對應的 `.sign` 簽章檔，並驗證簽章：

```sh
wget "$KERNEL_URL/linux-$KERNEL_VERSION.tar.xz"
wget "$KERNEL_URL/linux-$KERNEL_VERSION.tar.sign"
xz -dc "linux-$KERNEL_VERSION.tar.xz" | gpg --verify "linux-$KERNEL_VERSION.tar.sign" -
```

變更版本之後，請用 `make olddefconfig` 依新原始碼更新 defconfig，
讓重新命名或移除的選項在儲存 `config/kernel/x86_64_efi_defconfig`
之前被正確處理。

## 建置

```sh
make bootstrap   # 交叉編譯工具鏈
make kernel      # Linux 核心
make rootfs      # 基礎使用者空間
make packages    # 建立封存檔，並將 provisioned/persistent 安裝到 rootfs
make image       # output/ 中最終的可開機構件
make test        # 開機／冒煙測試
```

針對 x86-64 UEFI 映像檔：

```sh
make image-x86_64-efi
make test-x86_64-efi   # QEMU + OVMF 序列主控台冒煙測試
```

磁碟配置、韌體需求與寫入實體硬體的說明請見
[x86_64-efi.md](x86_64-efi.md)。`make image-x86_64-efi` 建置的救援
initramfs 說明見 [recovery.md](recovery.md)；套件類型與安裝程式規則見
[packages.md](packages.md)。

也可以直接呼叫驅動程式：`scripts/build.sh <stage>`。

## 新增套件

1. 在 `packages/core/`、`packages/net/`、`packages/extra/` 或新的層級目錄
   中加入配方（recipe）。配方必須支援 `DESTDIR`。
2. 在 `config/packages.conf` 加入 `name|version|type|url|recipe`，其中
   `type` 為 `included`、`provisioned` 或 `persistent`。
3. 執行 `make packages`，並檢查 `output/packages/manifest.txt`。

不需要修改建置驅動程式：套件流程會直接讀取清單。各類型的意義請見
[packages.md](packages.md)。

## 疑難排解

所有階段都會載入 `scripts/lib/common.sh`，因此 `log`、`warn` 與 `die`
的行為一致。若要追蹤單一階段，請執行
`bash -x scripts/build.sh <stage>`。
