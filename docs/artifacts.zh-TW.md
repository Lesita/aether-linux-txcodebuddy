# 已提交的建置產出
> 語言：[English](artifacts.md) | 繁體中文（臺灣，國語）

只以 shell 腳本存在的發行版，並不算發行版。因此本儲存庫把建置的實際產出提交在
`artifacts/`，包含安裝 ISO——編譯完成的作業系統封裝成單一可開機檔案。只有
512 MiB 磁碟映像因體積過大而不納入 Git。

## 已提交的內容

| 路徑 | 內容 | 產生指令 |
| --- | --- | --- |
| `artifacts/kernel/<release>/bzImage` | 可開機的壓縮 kernel 映像 | `make kernel` |
| `artifacts/kernel/<release>/System.map.xz` | 對應同一映像的符號表 | `make kernel` |
| `artifacts/kernel/<release>/config-<release>` | 建置實際使用的解析後 `.config` | `make kernel` |
| `artifacts/kernel/<release>/modules-<release>.tar.zst` | 32 個可載入模組與 `modules.dep` | `make kernel` |
| `artifacts/kernel/<release>/kernel-build.txt` | 版本、tarball SHA-256、編譯器、大小 | `make kernel` |
| `artifacts/userland/x86_64/busybox-<ver>-static` | 系統 userland，靜態連結 | `make rootfs` |
| `artifacts/userland/x86_64/dropbear-<ver>-static` | SSH 伺服器/客戶端執行檔 | `make packages` |
| `artifacts/initramfs/x86_64/recovery.cpio.gz` | 救援主控台 initramfs | `make image` |
| `artifacts/packages/x86_64/pool/*.tar.gz` | 六個套件壓縮檔 | `make packages` |
| `artifacts/packages/x86_64/manifest.txt` | 套件分類、鎖定旗標、校驗和 | `make packages` |
| `artifacts/iso/x86_64/aether-<ver>-x86_64-dvd.iso` | UEFI El Torito 安裝 DVD：GRUB、kernel、救援 initramfs、套件池 | `make dvd` |
| `artifacts/SHA256SUMS` | 上述所有檔案的校驗和 | `make publish` |
| `artifacts/INVENTORY.txt` | 自動產生的檔案清單與位元組大小 | `make publish` |

## 未提交的內容

| 產出物 | 大小 | 位置 |
| --- | --- | --- |
| `aether-0.1.0-dev-x86_64-efi.img` | 512 MiB | GitHub release 附件 |

可用 `make image` 重新產生。Git 儲存的是內容，不是磁碟映像；512 MiB 的二進位檔
會跟著每一次 clone 被複製到所有貢獻者端。ISO 為 23 MiB，低於 GitHub 的單檔上限，
因此是一般提交的 blob——不需 LFS，`git clone` 之後即可使用。

## 驗證已提交的內容

```sh
cd artifacts && sha256sum -c SHA256SUMS
```

每一筆都必須顯示 `OK`。kernel 摘要也可與 `kernel-build.txt` 記錄的上游 tarball
比對：

```sh
sha256sum sources/linux-7.3.8.tar.xz     # 必須等於 tarball_sha256
```

## 重建並比對

```sh
make kernel rootfs packages image dvd publish
git status --short artifacts/
```

kernel 階段在不同編譯器版本之間並非位元級可重現：`kernel-build.txt` 會記錄所用
編譯器，因此換了 `gcc` 而摘要改變屬預期，同一個 `gcc` 而摘要改變則否。BusyBox、
musl 與套件壓縮檔在固定工具鏈下為確定性輸出。

## 來源追溯

每個已提交的二進位檔都可追溯至 `sources/upstream/` 中的 tarball，建置過程不下載：

| 產出物 | 來源 |
| --- | --- |
| `bzImage`、模組 | `linux-7.3.8.tar.xz` + `config/kernel/*` |
| `busybox-*-static` | `busybox-1.36.1.tar.bz2` + `musl-1.2.4.tar.gz` |
| `dropbear-*-static` | `dropbear-2024.86.tar.bz2` + musl |
| `recovery.cpio.gz` | BusyBox + 本樹的 `recovery/*` 腳本 |
| 套件壓縮檔 | 相同原始碼，依配方分階段安裝 |
| `BOOTX64.EFI`（媒體內） | `grub-2.12.tar.xz`，由 `make grub` 建置 |

`make sources` 會重新驗證摘要。映像中不會複製任何來自建置宿主機發行版的二進位檔。

## 可重現性

搭配 `config/build.conf` 中鎖定的 `SOURCE_DATE_EPOCH`：

- BusyBox 執行檔在乾淨建置間位元相同（刪除建置樹後重建兩次驗證）。
- 套件壓縮檔在乾淨建置間位元相同（`tar` 成員排序、固定 mtime 與 owner、`gzip -n`）。
- 救援 initramfs 位元相同（`cpio --reproducible`、`gzip -n`）。
- kernel 映像在相同輸入與相同編譯器下位元相同：`KBUILD_BUILD_USER`、
  `KBUILD_BUILD_HOST`、`KBUILD_BUILD_VERSION` 與 `KBUILD_BUILD_TIMESTAMP`
  皆由 `SOURCE_DATE_EPOCH` 鎖定，使建置主機、建置時間與建置序號不再進入映像。
  換用不同編譯器版本仍會改變摘要；`kernel-build.txt` 會記錄產生該映像的編譯器。

驗證方式：把儲存庫 clone 到空目錄後執行 `make all`，每個已提交的二進位產出
——`bzImage`、模組 tarball、`System.map.xz`、`busybox`、`dropbear`、
initramfs 與全部六個套件壓縮檔——皆位元相同。

有三個產生的中繼資料檔會不同，因為它們記錄了建置時間：`kernel-build.txt`
（`built=`），連帶使 `SHA256SUMS` 與 `INVENTORY.txt` 不同。它們描述的內容完全相同。

已提交的 ISO **並非**位元可重現：其內含的 FAT 開機映像與 GRUB EFI 執行檔帶有
建置時間資訊，ISO 卷冊也記錄了建立時間。其內容——kernel、initramfs、套件、
GRUB 模組——就是上述可重現的檔案；容器本身的位元組尚不可重現。512 MiB 磁碟
映像情況相同（ext4 檔案系統與 GPT GUID 每次建置皆重新產生）。

## 直接開機已提交的內容

已提交的 kernel 與 initramfs 無需任何建置即可開機：

```sh
qemu-system-x86_64 -m 1024 \
  -kernel artifacts/kernel/7.3.8-aether/bzImage \
  -initrd artifacts/initramfs/x86_64/recovery.cpio.gz \
  -append "rdinit=/recovery/init console=ttyS0" \
  -display none -serial stdio
```

會進入與 DVD 相同的救援主控台。

已提交的 ISO 也能在 UEFI 韌體下開機，同樣進入該主控台：

```sh
cp /usr/share/OVMF/OVMF_VARS_4M.fd /tmp/aether-vars.fd
qemu-system-x86_64 -machine q35 -m 1024 \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd \
  -drive if=pflash,format=raw,file=/tmp/aether-vars.fd \
  -cdrom artifacts/iso/x86_64/aether-0.1.0-dev-x86_64-dvd.iso \
  -display none -serial stdio
```

DVD 選單在 10 秒後預設進入救援/安裝主控台；其餘項目提供純序列主控台、開機
既有 Aether 系統的子選單，以及韌體設定。
