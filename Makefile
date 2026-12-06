# Aether Linux - top-level build orchestration
# Run `make help` for available targets.

SHELL := /bin/bash
ROOT  := $(CURDIR)
SCRIPTS := $(ROOT)/scripts

CONFIG ?= $(ROOT)/config/build.conf

.PHONY: help config bootstrap kernel rootfs image clean test

help:
	@echo "Aether Linux build targets:"
	@echo "  make bootstrap   Build the host toolchain / cross compiler"
	@echo "  make kernel      Build the Linux kernel using config/kernel/aether_defconfig"
	@echo "  make rootfs      Build the base root filesystem into rootfs/"
	@echo "  make image       Assemble the final bootable image into output/"
	@echo "  make test        Run the test suite against the built image"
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

image: kernel rootfs
	$(SCRIPTS)/build.sh image

test:
	$(SCRIPTS)/build.sh test

clean:
	$(SCRIPTS)/build.sh clean
