# Documentation

> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Every document in this repository is provided in **both English and Traditional  
Chinese (Taiwan, 國語)**. Each English file has a sibling `.zh-TW.md`, and both  
files start with a language-switch link.

## Documentation language policy (required from now on)

1. Every new documentation file must be created in English **and** in  
   Traditional Chinese (Taiwan, 國語) as `<name>.zh-TW.md`.
2. Add the language-switch line immediately below the title in both files:
   ```md
   > Language: English | [繁體中文（臺灣）](<name>.zh-TW.md)
   ```

   ```md
   > 語言：[English](<name>.md) | 繁體中文（臺灣，國語）
   ```
3. Technical tokens stay in their original form: file paths, shell commands,  
   config keys, kernel options and code samples are not translated.
4. Chinese text uses Traditional Chinese with Taiwan usage (國語), not  
   Simplified Chinese. Preferred terms:
   | English            | 繁體中文（臺灣） |
   | ------------------ | -------- |
   | package            | 套件       |
   | kernel             | 核心       |
   | bootloader         | 開機載入器    |
   | installer          | 安裝程式     |
   | filesystem         | 檔案系統     |
   | firmware           | 韌體       |
   | disk image         | 磁碟映像檔    |
   | reproducible build | 可重現建置    |
   | recovery console   | 救援主控台    |
5. When an English document changes, update its Chinese counterpart in the  
   same commit.

## Source code attribution policy (required from now on)

Every source file — shell scripts, the `Makefile`, GRUB configs and build
configuration files — starts with an architecture-design credit:

```sh
# Architecture design: Li Ao <opensource@s.aoo.bike>
```

This credit identifies the **architecture designer only**. It is not an
authorship claim: do not add `Author:`, `Written by:`, `@author` or similar
tags naming Li Ao (or anyone else) as the author of the code.

`boot/grub/embed.cfg` is embedded in the GRUB EFI application, and GRUB's early
parser rejects `#` comment lines there. The same credit is therefore stored as
a GRUB variable: `set aether_arch_designer="Li Ao <opensource@s.aoo.bike>"`.

Files generated under `rootfs/` inherit the credit through the recipes that
create them; do not edit those generated files directly.

## Document index

| Document                          | English                                       | 繁體中文（臺灣）                                                  |
| --------------------------------- | --------------------------------------------- | --------------------------------------------------------- |
| Project overview                  | [README.md](../README.md)                     | [README.zh-TW.md](../README.zh-TW.md)                     |
| Architecture                      | [architecture.md](architecture.md)            | [architecture.zh-TW.md](architecture.zh-TW.md)            |
| Committed build artifacts         | [artifacts.md](artifacts.md)                  | [artifacts.zh-TW.md](artifacts.zh-TW.md)                  |
| Build guide                       | [build-guide.md](build-guide.md)              | [build-guide.zh-TW.md](build-guide.zh-TW.md)              |
| Packages and installation classes | [packages.md](packages.md)                    | [packages.zh-TW.md](packages.zh-TW.md)                    |
| Windows-compatible command line | [windows-compat.md](windows-compat.md) | [windows-compat.zh-TW.md](windows-compat.zh-TW.md) |
| Recovery console                  | [recovery.md](recovery.md)                    | [recovery.zh-TW.md](recovery.zh-TW.md)                    |
| x86-64 UEFI boot path             | [x86\_64-efi.md](x86_64-efi.md)               | [x86\_64-efi.zh-TW.md](x86_64-efi.zh-TW.md)               |
| Boot configuration                | [boot/README.md](../boot/README.md)           | [boot/README.zh-TW.md](../boot/README.zh-TW.md)           |
| EFI boot layout                   | [boot/efi/README.md](../boot/efi/README.md)   | [boot/efi/README.zh-TW.md](../boot/efi/README.zh-TW.md)   |
| GRUB configuration                | [boot/grub/README.md](../boot/grub/README.md) | [boot/grub/README.zh-TW.md](../boot/grub/README.zh-TW.md) |
| Bootstrap                         | [bootstrap/README.md](../bootstrap/README.md) | [bootstrap/README.zh-TW.md](../bootstrap/README.zh-TW.md) |
| Kernel                            | [kernel/README.md](../kernel/README.md)       | [kernel/README.zh-TW.md](../kernel/README.zh-TW.md)       |
| Vendored sources                  | [sources/README.md](../sources/README.md)     | [sources/README.zh-TW.md](../sources/README.zh-TW.md)     |
| Packages directory                | [packages/README.md](../packages/README.md)   | [packages/README.zh-TW.md](../packages/README.zh-TW.md)   |
| Root filesystem                   | [rootfs/README.md](../rootfs/README.md)       | [rootfs/README.zh-TW.md](../rootfs/README.zh-TW.md)       |
| Build scripts                     | [scripts/README.md](../scripts/README.md)     | [scripts/README.zh-TW.md](../scripts/README.zh-TW.md)     |
| Tests                             | [tests/README.md](../tests/README.md)         | [tests/README.zh-TW.md](../tests/README.zh-TW.md)         |
| Tools                             | [tools/README.md](../tools/README.md)         | [tools/README.zh-TW.md](../tools/README.zh-TW.md)         |
