# 套件

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

個別套件的建置配方。每個配方都是一支 shell 腳本，負責下載、設定、
建置並把單一元件安裝到暫存目錄。

| 目錄 | 內容 |
| --- | --- |
| `core/` | 基礎系統：musl、BusyBox、經常用到的工具程式 |
| `net/` | 網路元件（Dropbear SSH） |
| `extra/` | 選用診斷工具與 Windows 相容的 `win` 命令列套件 |
| `desktop/` | KDE Frameworks、Plasma、Gear 與 SDDM |
| `security/` | PKI、智慧卡、Secure Boot 與端點／MDM 工具組 |
| `lib/` | 共用的上游建置輔助函式（不是套件） |

配方會從 `scripts/packages.sh` 收到 `DESTDIR`，且必須安裝到該目錄。
若未設定 `DESTDIR`，則會依舊路徑安裝到 `rootfs/`。

套件、版本與安裝類型的權威來源是 `config/packages.conf`。
`included`、`provisioned` 與 `persistent` 三種類型的定義，以及安裝程式
的鎖定機制，請見 [docs/packages.md](../docs/packages.md)。

`installer.sh` 是執行期套件工具；它會被複製到救援 initramfs，
並由 `recovery/packages.sh` 操作。
