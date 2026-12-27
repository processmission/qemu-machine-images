#!/usr/bin/env bash

set -euo pipefail

# shellcheck source=scripts/machine-image.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/../../../scripts/machine-image.sh"

machine_image_launcher_init "${BASH_SOURCE[0]}" "$@"

# Validate only the release images consumed by the selected boot mode
case "${MACHINE_IMAGE_BOOT_MODE}" in
    linux) required_images=("${LINUX_IMAGES[@]}") ;;
    *) machine_image_die "unimplemented boot mode: ${MACHINE_IMAGE_BOOT_MODE}" ;;
esac

machine_image_prepare \
    "${MACHINE_IMAGE_REPO_ROOT}" \
    "${ARCHITECTURE}" \
    "${QEMU_MACHINE}" \
    "${RELEASE_ASSET_PREFIX}" \
    "${required_images[@]}"

# The eMMC image carries a single ext4 partition, and QEMU builds the device
# tree for the machine model, so no vendor DTB or firmware image is needed
default_append='console=ttyS0,115200n8 earlycon=uart8250,mmio32,0x2016000 root=/dev/mmcblk0p1 rootfstype=ext4 rw rootwait'

machine_image_exec "${QEMU_EXECUTABLE}" \
    -machine "${QEMU_MACHINE}" \
    -accel tcg,thread=multi \
    -cpu cortex-a55 \
    -smp 8 \
    -m 2G \
    -display none \
    -monitor none \
    -serial stdio \
    -no-reboot \
    -kernel "${MACHINE_IMAGE_DIR}/Image" \
    -append "${QEMU_LINUX_APPEND:-${default_append}}" \
    -drive "file=${MACHINE_IMAGE_DIR}/ax650x-pyramid.img,if=sd,format=raw,snapshot=on" \
    "${MACHINE_IMAGE_QEMU_ARGUMENTS[@]}"
