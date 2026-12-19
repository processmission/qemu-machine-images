#!/usr/bin/env bash

set -euo pipefail

# shellcheck source=scripts/machine-image.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/../../../scripts/machine-image.sh"

machine_image_launcher_init "${BASH_SOURCE[0]}" "$@"

required_images=("${LINUX_IMAGES[@]}")

machine_image_prepare \
    "${MACHINE_IMAGE_REPO_ROOT}" \
    "${ARCHITECTURE}" \
    "${QEMU_MACHINE}" \
    "${RELEASE_ASSET_PREFIX}" \
    "${required_images[@]}"

boot_arguments=(
    -kernel "${MACHINE_IMAGE_DIR}/Image"
    -initrd "${MACHINE_IMAGE_DIR}/rootfs.cpio.gz"
    -append "${QEMU_LINUX_APPEND:-console=ttyS2,1500000n8 earlycon=uart8250,mmio32,0xfeb50000,1500000n8 rdinit=/init}"
)

machine_image_exec "${QEMU_EXECUTABLE}" \
    -machine "${QEMU_MACHINE},rknpu=on" \
    -smp 8 \
    -m 2G \
    -display none \
    -monitor none \
    -no-reboot \
    -serial stdio \
    "${boot_arguments[@]}" \
    "${MACHINE_IMAGE_QEMU_ARGUMENTS[@]}"
