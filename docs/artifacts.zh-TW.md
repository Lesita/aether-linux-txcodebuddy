# 已提交的建置產出
> 語言：[English](artifacts.md) | 繁體中文（臺灣，國語）

只以 shell 腳本存在的發行版，並不算發行版。因此本儲存庫把建置的實際產出提交在
`artifacts/`，只有兩個媒體映像檔因體積過大而不納入 Git。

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
| `artifacts/SHA256SUMS` | 上述所有檔案的校驗和 | `make publish` |
| `artifacts/INVENTORY.txt` | 自動產生的檔案清單與位元組大小 | `make publish` |

## 未提交的內容

| 產出物 | 大小 | 位置 |
| --- | --- | --- |
| `aether-0.1.0-dev-x86_64-efi.img` | 512 MiB | GitHub release 附件 |
| `aether-0.1.0-dev-x86_64-dvd.iso` | 23 MiB | GitHub release 附件 |

兩者都可用 `make image` 與 `make dvd` 重新產生。Git 儲存的是內容，不是磁碟映像；
512 MiB 的二進位檔會跟著每一次 clone 被複製到所有貢獻者端。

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
