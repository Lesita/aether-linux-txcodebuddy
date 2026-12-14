# Architecture design: Li Ao <opensource@s.aoo.bike>
# Aether Linux - top-level build orchestration
# Run `make help` for available targets.

SHELL := /bin/bash
ROOT  := $(CURDIR)
SCRIPTS := $(ROOT)/scripts

CONFIG ?= $(ROOT)/config/build.conf

.PHONY: help config sources bootstrap grub kernel rootfs packages image dvd publish clean test image-x86_64-efi test-x86_64-efi all

help:
	@echo "Aether Linux build targets:"
	@echo "  make sources     Verify the vendored sources against sources/SHA256SUMS"
	@echo "  make bootstrap   Build the musl toolchain (compiler, libc headers, UAPI)"
	@echo "  make grub        Build GRUB from source (bootloader for ESP and DVD)"
	@echo "  make kernel      Build Linux $(KERNEL_VERSION) from config/kernel/*.fragment"
	@echo "  make rootfs      Build the base root filesystem into rootfs/"
	@echo "  make packages    Build package archives and install provisioned/persistent ones"
	@echo "  make image       Assemble the final bootable image into output/"
	@echo "  make dvd         Assemble the UEFI installation DVD (ISO) into output/"
	@echo "  make publish     Copy build outputs into artifacts/ (committed to Git)"
	@echo "  make test        Run the test suite against the built image"
	@echo "  make image-x86_64-efi   Build a GPT/UEFI disk image (x86_64)"
	@echo "  make test-x86_64-efi    Boot that image under QEMU + OVMF"
	@echo "  make clean       Remove generated artifacts (keeps sources/config)"

config:
	@test -f $(CONFIG) || { echo "Missing $(CONFIG): copy config/build.conf.example first"; exit 1; }
	@echo "Loaded configuration from $(CONFIG)"

sources:
	$(SCRIPTS)/build.sh sources

bootstrap:
	$(SCRIPTS)/build.sh bootstrap

grub:
	$(SCRIPTS)/build.sh grub

kernel:
	$(SCRIPTS)/build.sh kernel

rootfs:
	$(SCRIPTS)/build.sh rootfs

packages:
	$(SCRIPTS)/build.sh packages

image: kernel rootfs packages grub
	$(SCRIPTS)/build.sh image

dvd: kernel rootfs packages grub
	$(SCRIPTS)/build.sh dvd

publish:
	$(SCRIPTS)/build.sh publish

# Full pipeline, sources first: verify -> toolchain -> bootloader -> userland
# -> packages -> kernel -> media -> artifacts.
# image/dvd are invoked directly rather than as prerequisites: they are phony
# and depend on the stage targets, so listing them here would rebuild every
# stage once per media target.
all: sources bootstrap grub rootfs packages kernel
	$(SCRIPTS)/build.sh image
	$(SCRIPTS)/build.sh dvd
	$(SCRIPTS)/build.sh publish

test:
	$(SCRIPTS)/build.sh test

# Explicit x86_64 UEFI targets (also reachable via TARGET_ARCH=x86_64 make image/test)
image-x86_64-efi: kernel rootfs packages grub
	$(SCRIPTS)/arch/x86_64-efi/make-image.sh

test-x86_64-efi:
	$(ROOT)/tests/x86_64-efi/boot-test.sh

clean:
	$(SCRIPTS)/build.sh clean
