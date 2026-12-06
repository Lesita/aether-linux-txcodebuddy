# Build scripts

- `build.sh` — stage dispatcher invoked by the top-level `Makefile`.
- `lib/common.sh` — shared paths, config loading, and logging helpers.

Add new per-stage implementations here and wire them into the `case` block in
`build.sh`.
