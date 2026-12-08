# Aether Linux 救援主控台

> 語言：[English](recovery.md) | 繁體中文（臺灣，國語）

救援主控台是一個從 initramfs 開機的精簡、自給自足 Linux 環境。它不依賴
已安裝的根檔案系統，因此即使已安裝的作業系統損毀或無法開機，仍然可以使用。

## 開機方式

GRUB 子選單中的 **Aether Linux Recovery (management console)** 會用下列
參數載入同一個核心：

```
linux   /EFI/AETHER/vmlinuz ro console=tty0 console=ttyS0,115200 rdinit=/recovery/init
initrd  /EFI/AETHER/recovery.cpio.gz
```

initramfs 包含靜態 BusyBox 執行檔、腳本需要的 applet 符號連結，以及
`recovery/` 底下的檔案。`rdinit=/recovery/init` 會啟動救援 init，
而不是已安裝系統的 `/init`。

## 主選單

| 選項 | 動作 |
| --- | --- |
| 1 | 顯示系統資訊（階層式選單） |
| 2 | 把已安裝的 Aether 系統掛載到 `/mnt/aether` |
| 3 | 卸載已安裝的 Aether 系統 |
| 4 | 在已安裝系統中開啟 shell（`chroot`） |
| 5 | 開啟一般救援 shell |
| 6 | 重新開機 |
| 7 | 關機 |
| 8 | 重新開機並進入 UEFI 韌體設定公用程式 |
| 9 | 管理軟體套件（`included`、`provisioned`、`persistent`） |
| 0 | 重新啟動選單 |

### 重新開機進入韌體設定

選項 8 會執行 `recovery/firmware.sh`。在 UEFI 開機環境下，它會在
`/sys/firmware/efi/efivars/` 中的 `OsIndications` 變數裡設定
`EFI_OS_INDICATIONS_BOOT_TO_FW_UI` 位元（位元 0），然後重新開機。
大多數 x86-64 UEFI 韌體會因此進入其設定公用程式。如果該變數是唯讀的，
或韌體忽略此指示，腳本會回報失敗並返回選單；仍可使用韌體本身的開機選單。

GRUB 子選單中的 **Reboot into UEFI firmware setup** 也會在作業系統啟動前
呼叫 GRUB 標準的 `fwsetup` 指令（模組 `efifwsetup`），達到相同目的。

## 套件管理

選項 9 會開啟 `recovery/packages.sh` 子選單，其後端是
`packages/installer.sh`。它可以列出 DVD 上的套件、把套件安裝到已掛載的
系統、移除套件，以及驗證 persistent 套件是否仍然存在。安裝與移除前
必須先掛載已安裝的系統（主選單選項 2）。

安裝程式會從 DVD 讀取 `EFI/AETHER/packages/manifest.txt`，並拒絕移除
`locked` 欄位為 `yes` 的任何套件：

```
error: 'busybox' is a persistent package and cannot be removed by the installer.
```

Included 套件不會預先安裝；系統掛載後可用 **Install a package** 選擇安裝。
Provisioned 與 persistent 套件已經安裝在作業系統映像檔中。DVD 套件目錄
包含選用的 KDE Plasma 桌面、PKI、智慧卡、Secure Boot 與 MDM 工具組，
以及 Windows 相容的 `win` 命令列套件。完整的類型定義與清單格式請見
[packages.md](packages.md)。

## 系統資訊分頁

選項 1 會開啟 `recovery/tabs.sh`，這是一個全螢幕的分頁檢視。目前選中的
分頁會以括號標示，按 **左** 與 **右** 方向鍵可立即切換分頁，不需要按
Enter。若終端機不傳送方向鍵序列，可用 `h` 與 `l` 代替；`q` 則返回主選單。
分頁在兩端都會循環。

分頁依序如下：

| 分頁 | 內容 |
| --- | --- |
| **All** | 結合所有區段的完整報告 |
| **CPU** | 型號、處理器數量、架構、功能旗標 |
| **Mem** | `MemTotal`、`MemFree`、`MemAvailable`、緩衝區、快取、swap |
| **PCI** | 匯流排位址、來自 sysfs 的 vendor/device/class ID |
| **USB** | Vendor/product ID、製造商與產品名稱 |
| **I2C** | sysfs 裝置名稱與 `/dev/i2c-*` 節點 |
| **Disk** | 區塊裝置、容量、分割區、`fdisk -l` |
| **Net** | 網路介面名稱與 MAC 位址、`ifconfig -a` |
| **FW** | UEFI 模式／位元數、DMI 製造商／產品／BIOS 版本 |
| **IRQ** | `/proc/interrupts` 與已載入模組 |
| **Kern** | `uname -a`、uptime、`dmesg` 結尾 |

分頁列由救援 shell 直接繪製。輸入透過 BusyBox `stty` 與 `dd` 以
非 canonical、不回顯模式讀取，因此 `ESC [ C`、`ESC [ D`（以及
`ESC O C/D`）會被識別為方向鍵。結束時會以 `stty sane` 還原終端機設定。

PCI、USB 與 I2C 的資料來自 sysfs，因此 initramfs 內不需要 `lspci` 之類
的使用者空間工具。I2C 列舉需要在 `config/kernel/x86_64_efi_defconfig`
中啟用 `CONFIG_I2C=y`。

## 掛載已安裝的作業系統

選項 2 會用 BusyBox `findfs` 尋找標籤為 `AETHER-ROOT` 的檔案系統，
以 ext4 掛載到 `/mnt/aether`，然後把標籤為 `AETHER-EFI` 的 ESP 掛載到
`/mnt/aether/boot/efi`。選項 4 會在目標環境中 bind-mount `/dev`，
並掛載 `/proc` 與 `/sys`，再執行 `chroot /mnt/aether /bin/sh`。

這些標籤定義在 `config/arch/x86_64-efi.conf`（`ROOT_LABEL` 與
`ESP_LABEL`）。如果改名，也必須更新 `recovery/mount.sh`。

## 建置與使用

```sh
cp config/build.conf.example config/build.conf
make rootfs                       # 把靜態 BusyBox 安裝到 rootfs/bin/
make image-x86_64-efi             # 同時把 recovery.cpio.gz 建置到 ESP
make test-x86_64-efi              # QEMU/OVMF 冒煙測試
```

initramfs 由 `scripts/arch/x86_64-efi/make-recovery-initramfs.sh` 建置，
需要 `cpio`、`gzip` 與 `rootfs/bin/busybox` 中的靜態 BusyBox。
檔案順序經過排序，且停用 gzip 時間戳記，以確保建置可重現。

## 新增管理任務

在 `recovery/menu.sh` 中加入項目。可重複使用的邏輯放在 `recovery/`
底下的新腳本，把檔名加入 `make-recovery-initramfs.sh` 的複製清單，
並把新用到的 BusyBox applet 名稱加入 `config/arch/x86_64-efi.conf` 的
`RECOVERY_APPLETS`。只新增選單項目時，不需要變更核心或映像檔配置。
