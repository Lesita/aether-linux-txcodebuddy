# Tests

Image verification and regression tests.

Planned coverage:
- boot the image in QEMU and confirm a login prompt,
- verify expected files in the rootfs,
- check that `SOURCE_DATE_EPOCH` produces byte-identical rebuilds.

No tests are implemented yet in Phase 0.
