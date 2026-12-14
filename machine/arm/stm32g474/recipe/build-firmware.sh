#!/usr/bin/env bash
#
# SPDX-FileCopyrightText: Copyright The Zephyr Project Contributors
#
# SPDX-License-Identifier: Apache-2.0
#
# Build the three ARDEP/STM32G474 QEMU images from a prepared west workspace.

set -euo pipefail

readonly WORKSPACE="${1:?usage: build-firmware.sh WORKSPACE DIST}"
readonly DIST="${2:?usage: build-firmware.sh WORKSPACE DIST}"
readonly RECIPE_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly IMAGES_DIR="${DIST}/images"
readonly BUILD_ROOT="${WORKSPACE}/build"
readonly ARDEP_DIR="${WORKSPACE}/ardep"
readonly ZEPHYR_DIR="${WORKSPACE}/zephyr"

export ZEPHYR_BASE="${ZEPHYR_DIR}"
export ZEPHYR_SDK_INSTALL_DIR="${ZEPHYR_SDK_INSTALL_DIR:-/opt/zephyr-sdk-1.0.1}"
export ZEPHYR_TOOLCHAIN_VARIANT=zephyr
export CMAKE_BUILD_PARALLEL_LEVEL="${JOBS:-$(nproc)}"

readonly QEMU_OVERLAY="${RECIPE_DIR}/qemu-hsi16.overlay"
readonly QEMU_CONF="${RECIPE_DIR}/qemu-direct.conf"

mkdir -p "${IMAGES_DIR}" "${BUILD_ROOT}"

build_direct() {
    local name="$1"
    local source="$2"
    local output="$3"

    west build -b ardep "${source}" -d "${BUILD_ROOT}/${name}" -- \
        -DEXTRA_DTC_OVERLAY_FILE="${QEMU_OVERLAY}" \
        -DEXTRA_CONF_FILE="${QEMU_CONF}"
    install -m 0644 "${BUILD_ROOT}/${name}/zephyr/zephyr.bin" "${output}"
}

build_direct hello "${ZEPHYR_DIR}/samples/hello_world" \
    "${IMAGES_DIR}/stm32g474-zephyr-hello.bin"
build_direct uart "${ARDEP_DIR}/samples/uart" \
    "${IMAGES_DIR}/ardep-v2-zephyr-uart.bin"

# The MCUboot image is the ARDEP default three-domain sysbuild build.
west build -b ardep --sysbuild "${ARDEP_DIR}/samples/led" -d "${BUILD_ROOT}/led"
python3 "${RECIPE_DIR}/merge-flash.py" "${BUILD_ROOT}/led" \
    "${IMAGES_DIR}/ardep-v2-mcuboot-led-flash.bin"

ls -l "${IMAGES_DIR}"
