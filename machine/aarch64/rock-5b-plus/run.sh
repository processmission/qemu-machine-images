#!/usr/bin/env bash

set -euo pipefail

# shellcheck source=scripts/machine-image.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/../../../scripts/machine-image.sh"

machine_image_launcher_init "${BASH_SOURCE[0]}" "$@"

case "${MACHINE_IMAGE_BOOT_MODE}" in
    direct) required_images=("${DIRECT_IMAGES[@]}") ;;
    firmware) required_images=("${FIRMWARE_IMAGES[@]}") ;;
    *) machine_image_die "unimplemented boot mode: ${MACHINE_IMAGE_BOOT_MODE}" ;;
esac

machine_image_prepare \
    "${MACHINE_IMAGE_REPO_ROOT}" \
    "${ARCHITECTURE}" \
    "${QEMU_MACHINE}" \
    "${RELEASE_ASSET_PREFIX}" \
    "${required_images[@]}"

case "${MACHINE_IMAGE_BOOT_MODE}" in
    direct)
        boot_arguments=(
            -kernel "${MACHINE_IMAGE_DIR}/Image"
            -dtb "${MACHINE_IMAGE_DIR}/rock-5b-plus.dtb"
            -initrd "${MACHINE_IMAGE_DIR}/rootfs.cpio.gz"
            -append "${QEMU_LINUX_APPEND:-console=ttyS2,1500000n8 earlycon clk_ignore_unused loglevel=7 rdinit=/init}"
        )
        ;;
    firmware)
        boot_arguments=(
            -drive "if=sd,index=0,file=${MACHINE_IMAGE_DIR}/rock-5b-plus-linux.raw,format=raw,snapshot=on"
        )
        ;;
esac

machine_image_exec "${QEMU_EXECUTABLE}" \
    -machine "${QEMU_MACHINE}" \
    -accel tcg \
    -global dw8250.fifo-size=64 \
    -smp 1 \
    -m 1G \
    -display none \
    -monitor none \
    -no-reboot \
    -serial stdio \
    "${boot_arguments[@]}" \
    "${MACHINE_IMAGE_QEMU_ARGUMENTS[@]}"
