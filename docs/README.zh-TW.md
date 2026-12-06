# 文件索引

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

本儲存庫中的每份文件都同時提供 **英文與繁體中文（臺灣，國語）** 版本。
每個英文檔案都有一個對應的 `.zh-TW.md` 兄弟檔，兩個檔案開頭都有語言切換連結。

## 文件語言政策（日後必須遵守）

1. 每份新文件都必須同時建立英文版與繁體中文（臺灣，國語）版，
   中文檔名為 `<name>.zh-TW.md`。
2. 兩個檔案都要在標題正下方加入語言切換行：

   ```md
   > Language: English | [繁體中文（臺灣）](<name>.zh-TW.md)
   ```

   ```md
   > 語言：[English](<name>.md) | 繁體中文（臺灣，國語）
   ```

3. 技術用語保持原樣：檔案路徑、shell 指令、設定鍵、核心選項與程式碼
   範例都不翻譯。
4. 中文使用臺灣習慣的繁體中文（國語），不使用簡體字。建議譯法：

   | English | 繁體中文（臺灣） |
   | --- | --- |
   | package | 套件 |
   | kernel | 核心 |
   | bootloader | 開機載入器 |
   | installer | 安裝程式 |
   | filesystem | 檔案系統 |
   | firmware | 韌體 |
   | disk image | 磁碟映像檔 |
   | reproducible build | 可重現建置 |
   | recovery console | 救援主控台 |

5. 英文文件變更時，必須在同一次提交中同步更新對應的中文版本。

## 文件索引

| 文件 | English | 繁體中文（臺灣） |
| --- | --- | --- |
| 專案總覽 | [README.md](../README.md) | [README.zh-TW.md](../README.zh-TW.md) |
| 架構 | [architecture.md](architecture.md) | [architecture.zh-TW.md](architecture.zh-TW.md) |
| 建置指南 | [build-guide.md](build-guide.md) | [build-guide.zh-TW.md](build-guide.zh-TW.md) |
| 套件與安裝類型 | [packages.md](packages.md) | [packages.zh-TW.md](packages.zh-TW.md) |
| 救援主控台 | [recovery.md](recovery.md) | [recovery.zh-TW.md](recovery.zh-TW.md) |
| x86-64 UEFI 開機路徑 | [x86_64-efi.md](x86_64-efi.md) | [x86_64-efi.zh-TW.md](x86_64-efi.zh-TW.md) |
| 開機設定 | [boot/README.md](../boot/README.md) | [boot/README.zh-TW.md](../boot/README.zh-TW.md) |
| EFI 開機配置 | [boot/efi/README.md](../boot/efi/README.md) | [boot/efi/README.zh-TW.md](../boot/efi/README.zh-TW.md) |
| GRUB 設定 | [boot/grub/README.md](../boot/grub/README.md) | [boot/grub/README.zh-TW.md](../boot/grub/README.zh-TW.md) |
| Bootstrap | [bootstrap/README.md](../bootstrap/README.md) | [bootstrap/README.zh-TW.md](../bootstrap/README.zh-TW.md) |
| 核心 | [kernel/README.md](../kernel/README.md) | [kernel/README.zh-TW.md](../kernel/README.zh-TW.md) |
| 套件目錄 | [packages/README.md](../packages/README.md) | [packages/README.zh-TW.md](../packages/README.zh-TW.md) |
| 根檔案系統 | [rootfs/README.md](../rootfs/README.md) | [rootfs/README.zh-TW.md](../rootfs/README.zh-TW.md) |
| 建置腳本 | [scripts/README.md](../scripts/README.md) | [scripts/README.zh-TW.md](../scripts/README.zh-TW.md) |
| 測試 | [tests/README.md](../tests/README.md) | [tests/README.zh-TW.md](../tests/README.zh-TW.md) |
| 工具程式 | [tools/README.md](../tools/README.md) | [tools/README.zh-TW.md](../tools/README.zh-TW.md) |
