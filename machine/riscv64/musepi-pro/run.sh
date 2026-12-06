#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=scripts/machine-image.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/../../../scripts/machine-image.sh"
machine_image_launcher_init "${BASH_SOURCE[0]}" "$@"
machine_image_prepare "${MACHINE_IMAGE_REPO_ROOT}" "${ARCHITECTURE}" \
    "${QEMU_MACHINE}" "${RELEASE_ASSET_PREFIX}" "${REQUIRED_IMAGES[@]}"
machine_image_exec "${QEMU_EXECUTABLE}" -machine "${QEMU_MACHINE}" \
    -m 8G -display none -monitor none -serial stdio \
    -bios "${MACHINE_IMAGE_DIR}/fw_dynamic.bin" \
    -kernel "${MACHINE_IMAGE_DIR}/Image" \
    -initrd "${MACHINE_IMAGE_DIR}/rootfs.cpio" \
    -dtb "${MACHINE_IMAGE_DIR}/k1-musepi-pro-qemu.dtb" \
    -append 'console=ttyS0,115200 earlycon=uart8250,mmio32,0xd4017000,115200 rdinit=/init' \
    -no-reboot "${MACHINE_IMAGE_QEMU_ARGUMENTS[@]}"
