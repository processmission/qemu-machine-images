#!/usr/bin/env bash

set -euo pipefail

# shellcheck source=scripts/machine-image.sh
source "$(dirname -- "${BASH_SOURCE[0]}")/../../../scripts/machine-image.sh"

machine_image_launcher_init "${BASH_SOURCE[0]}" "$@"

# The archive is one asset for the whole directory, so the release cache is
# always keyed by the directory's machine; only the QEMU machine and the
# image differ between the boot modes.
machine=stm32g474

case "${MACHINE_IMAGE_BOOT_MODE}" in
    stm32g474)
        qemu_machine=stm32g474
        boot_image=stm32g474-zephyr-hello.bin
        ;;
    ardep-v2)
        qemu_machine=ardep-v2
        boot_image=stm32g474-zephyr-hello.bin
        ;;
    uart)
        qemu_machine=ardep-v2
        boot_image=ardep-v2-zephyr-uart.bin
        ;;
    mcuboot)
        qemu_machine=ardep-v2
        boot_image=ardep-v2-mcuboot-led-flash.bin
        ;;
esac

machine_image_prepare \
    "${MACHINE_IMAGE_REPO_ROOT}" "${ARCHITECTURE}" "${machine}" \
    "${RELEASE_ASSET_PREFIX}" "${boot_image}"

machine_image_exec "${QEMU_EXECUTABLE}" \
    -machine "${qemu_machine}" \
    -accel tcg \
    -kernel "${MACHINE_IMAGE_DIR}/${boot_image}" \
    -display none \
    -monitor none \
    -serial stdio \
    -no-reboot \
    "${MACHINE_IMAGE_QEMU_ARGUMENTS[@]}"
