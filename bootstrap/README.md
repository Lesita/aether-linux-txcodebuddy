# Bootstrap
> Language: English | [繁體中文（臺灣）](README.zh-TW.md)

Host-side tooling and the cross-compilation toolchain.

- `downloads/` — cached upstream source tarballs (gitignored).
- `build/` — intermediate build trees (gitignored).

The toolchain built here targets `TARGET_TRIPLE` from `config/build.conf` and is
used by every later stage. Phase 0 contains no toolchain recipe yet.
