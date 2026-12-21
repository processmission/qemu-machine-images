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

# The image ships a 12-partition eMMC layout; the root filesystem is partition 12
default_append='console=ttyS0,115200n8 earlycon=uart8250,mmio32,0x2016000 root=/dev/mmcblk0p12 rootfstype=ext4 rw rootwait blkdevparts=mmcblk0:1536K(uboot),1536K(uboot_bk),1M(env),20M(param),6M(logo),1M(dtb),64M(kernel),1M(atf),1M(optee),1M(recovery_dtb),74M(recovery),30380032K(rootfs) systemd.show_status=yes systemd.log_target=console'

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
    -kernel "${MACHINE_IMAGE_DIR}/Image-5.15.73-axera" \
    -append "${QEMU_LINUX_APPEND:-${default_append}}" \
    -drive "file=${MACHINE_IMAGE_DIR}/ax650x-ubuntu-22.04-emmc.qcow2,if=sd,format=qcow2,snapshot=on" \
    "${MACHINE_IMAGE_QEMU_ARGUMENTS[@]}"
