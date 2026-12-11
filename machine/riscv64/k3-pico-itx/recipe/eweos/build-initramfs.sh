#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
#
# Assemble the eweOS initramfs used by the K3 Pico-ITX functional test.

set -eu

readonly ROOTFS=/rootfs
readonly DIST=/dist
readonly DOWNLOAD_DIR=/work/dl
readonly RECIPE_DIR=/recipe/eweos
readonly OUTPUT_NAME=eweos-k3-initramfs.cpio.gz

: "${FASTFETCH_URL:?FASTFETCH_URL is required}"
: "${FASTFETCH_SHA256:?FASTFETCH_SHA256 is required}"
: "${YYJSON_URL:?YYJSON_URL is required}"
: "${YYJSON_SHA256:?YYJSON_SHA256 is required}"

verify() {
    printf '%s  %s\n' "$2" "$1" | sha256sum -c - >/dev/null
}

download() {
    url="$1"
    sha="$2"
    filename="$3"

    if [ ! -f "${DOWNLOAD_DIR}/${filename}" ] || ! verify "${DOWNLOAD_DIR}/${filename}" "${sha}"; then
        curl \
            --fail \
            --location \
            --retry 3 \
            --retry-all-errors \
            --output "${DOWNLOAD_DIR}/${filename}" \
            "${url}"
    fi
    verify "${DOWNLOAD_DIR}/${filename}" "${sha}"
}

extract() {
    tar \
        --extract \
        --use-compress-program=zstd \
        --file="${DOWNLOAD_DIR}/$1" \
        --directory="${ROOTFS}" \
        --no-same-owner \
        --no-same-permissions
}

mkdir -p "${DIST}" "${DOWNLOAD_DIR}"

download "${FASTFETCH_URL}" "${FASTFETCH_SHA256}" fastfetch.pkg.tar.zst
download "${YYJSON_URL}" "${YYJSON_SHA256}" yyjson.pkg.tar.zst

extract fastfetch.pkg.tar.zst
extract yyjson.pkg.tar.zst

find "${ROOTFS}" \
    \( -name .BUILDINFO -o -name .INSTALL -o -name .MTREE -o -name .PKGINFO \) \
    -delete

install -m 0755 "${RECIPE_DIR}/init" "${ROOTFS}/init"

mkdir -p \
    "${ROOTFS}/dev" \
    "${ROOTFS}/proc" \
    "${ROOTFS}/run" \
    "${ROOTFS}/sys" \
    "${ROOTFS}/tmp"

# The OCI rootfs and the directories created above carry timestamps from
# the build host. Pin every mtime so two builds produce identical bytes.
find "${ROOTFS}" -exec touch -h -d @0 {} +

(
    cd "${ROOTFS}"
    find . -print0 | LC_ALL=C sort -z | \
        cpio \
            --null \
            --create \
            --reproducible \
            --format=newc \
            --owner=0:0 2>/dev/null | \
        gzip -n -9
) > "${DIST}/${OUTPUT_NAME}"

sha256sum "${DIST}/${OUTPUT_NAME}"
