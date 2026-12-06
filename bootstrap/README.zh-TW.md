# Bootstrap（前置準備）

> 語言：[English](README.md) | 繁體中文（臺灣，國語）

建置主機端的工具與交叉編譯工具鏈。

- `downloads/` — 快取的上游原始碼壓縮檔（不納入版本控制）。
- `build/` — 中間建置目錄（不納入版本控制）。

此處建置的工具鏈以 `config/build.conf` 中的 `TARGET_TRIPLE` 為目標，
後續所有階段都會使用它。目前尚未提供工具鏈配方。
