# GRUB 設定

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

`grub.cfg` 是安裝到 ESP 中 `EFI/AETHER/grub.cfg` 的選單。它是一般的
GRUB 設定檔，因此可以使用註解。

`embed.cfg` 會傳給 `grub-mkimage -c`，並在 GRUB 早期開機階段執行。
請不要在裡面放註解：早期解析器會把 `#` 開頭的行回報為
`Unknown command`。它透過 FAT32 標籤（`AETHER-EFI`，定義於
`config/arch/x86_64-efi.conf`）尋找 ESP，設定模組與設定檔前綴，
再從 `EFI/AETHER/grub.cfg` 載入選單。標籤變更時必須同步修改。

選單本身有兩個最上層項目：`Aether Linux`（預設開機）與
`Aether Linux (Recovery)` 子選單。救援子選單會開機進入獨立的
initramfs，並以 `rdinit=/recovery/init` 啟動；它提供的管理選單請見
`docs/recovery.md`。選單中另有 **Reboot into UEFI firmware setup**，
使用 `efifwsetup` 模組的 GRUB `fwsetup` 指令。請務必把該模組保留在
`config/arch/x86_64-efi.conf` 的 `GRUB_MODULES` 中。
