# Architecture design: Li Ao <opensource@s.aoo.bike>
# Aether Linux - top-level build orchestration
# Run `make help` for available targets.

SHELL := /bin/bash
ROOT  := $(CURDIR)
SCRIPTS := $(ROOT)/scripts

CONFIG ?= $(ROOT)/config/build.conf

.PHONY: help config bootstrap kernel rootfs packages image clean test image-x86_64-efi test-x86_64-efi

help:
	@echo "Aether Linux build targets:"
	@echo "  make bootstrap   Build the host toolchain / cross compiler"
	@echo "  make kernel      Build the Linux kernel using config/kernel/aether_defconfig"
	@echo "  make rootfs      Build the base root filesystem into rootfs/"
	@echo "  make packages    Build package archives and install provisioned/persistent ones"
	@echo "  make image       Assemble the final bootable image into output/"
	@echo "  make test        Run the test suite against the built image"
	@echo "  make image-x86_64-efi   Build a GPT/UEFI disk image (x86_64)"
	@echo "  make test-x86_64-efi    Boot that image under QEMU + OVMF"
	@echo "  make clean       Remove generated artifacts (keeps sources/config)"

config:
	@test -f $(CONFIG) || { echo "Missing $(CONFIG): copy config/build.conf.example first"; exit 1; }
	@echo "Loaded configuration from $(CONFIG)"

bootstrap:
	$(SCRIPTS)/build.sh bootstrap

kernel:
	$(SCRIPTS)/build.sh kernel

rootfs:
	$(SCRIPTS)/build.sh rootfs

packages:
	$(SCRIPTS)/build.sh packages

image: kernel rootfs packages
	$(SCRIPTS)/build.sh image

test:
	$(SCRIPTS)/build.sh test

# Explicit x86_64 UEFI targets (also reachable via TARGET_ARCH=x86_64 make image/test)
image-x86_64-efi: kernel rootfs packages
	$(SCRIPTS)/arch/x86_64-efi/make-image.sh

test-x86_64-efi:
	$(ROOT)/tests/x86_64-efi/boot-test.sh

clean:
	$(SCRIPTS)/build.sh clean
