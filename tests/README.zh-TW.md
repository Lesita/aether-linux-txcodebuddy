# 測試

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

映像檔驗證與回歸測試。

## 現有測試

- `x86_64-efi/boot-test.sh` — 以 OVMF 開機原始映像檔，並在序列主控台
  等待 Aether 標誌或登入提示。
- `packages/test-package-types.sh` — 驗證三種套件類型、哪些內容進入
  作業系統映像檔、安裝程式的鎖定機制，以及 DVD 暫存流程；
  不需要工具鏈或網路即可執行。

```sh
make test-x86_64-efi
tests/packages/test-package-types.sh
```

## 預計新增

- 檢查根檔案系統中是否有預期的檔案，
- 確認 `SOURCE_DATE_EPOCH` 能產生位元組完全相同的重建結果。
