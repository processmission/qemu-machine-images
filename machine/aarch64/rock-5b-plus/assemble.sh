#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

images=output/images
work=$PWD
rootfs="${work}/rootfs"
disk="${images}/rock-5b-plus-linux.raw"
partition="${work}/boot.ext4"
partition_start=32768
partition_sectors=196608
spl_lba=64
fit_lba=16384

kernel_gzip=linux/boot/vmlinuz-6.1.43-15-rk2312
vendor_dtb=linux/usr/lib/linux-image-6.1.43-15-rk2312/rockchip/rk3588-rock-5b-plus.dtb
uboot_board=uboot/usr/lib/u-boot/rock-5b-plus

# Check each loader against the start of the next SD card region.
check_region() {
    local file=$1 start=$2 end=$3
    if [[ ! -s "$file" ]] || (( $(stat -c %s "$file") > (end - start) * 512 )); then
        echo "missing or oversized firmware: $file" >&2
        exit 1
    fi
}

check_region "$uboot_board/idbloader.img" "$spl_lba" "$fit_lba"
check_region "$uboot_board/u-boot.itb" "$fit_lba" "$partition_start"
cp "$vendor_dtb" "$images/rock-5b-plus.dtb"
./adapt-dtb.sh "$images/rock-5b-plus.dtb"
gzip -dc -- "${kernel_gzip}" > "${images}/Image"
mkdir -p -- "${rootfs}/boot/dtb/rockchip" "${rootfs}/boot/extlinux"
cp -- "${images}/Image" "${rootfs}/boot/Image"
cp -- "${images}/rootfs.cpio.gz" "${rootfs}/boot/initramfs.cpio.gz"
cp -- "${images}/rock-5b-plus.dtb" \
    "${rootfs}/boot/dtb/rockchip/rk3588-rock-5b-plus.dtb"
cat > "${rootfs}/boot/extlinux/extlinux.conf" <<'EOF'
default qemu
timeout 0
label qemu
    menu label Radxa ROCK 5B+ QEMU Linux
    linux /boot/Image
    initrd /boot/initramfs.cpio.gz
    fdt /boot/dtb/rockchip/rk3588-rock-5b-plus.dtb
    append console=ttyS2,1500000n8 earlycon clk_ignore_unused loglevel=7 rdinit=/init
EOF

truncate -s 128M "${disk}"
sgdisk --clear --disk-guid=5b358000-0000-4000-8000-000000000001 \
    --new="1:${partition_start}:$((partition_start + partition_sectors - 1))" \
    --partition-guid=1:5b358000-0000-4000-8000-000000000002 \
    --typecode=1:8300 --change-name=1:rootfs "${disk}"
truncate -s "$((partition_sectors * 512))" "${partition}"
mkfs.ext4 -q -F -L rootfs -d "${rootfs}" "${partition}"
dd if="${partition}" of="${disk}" bs=512 \
    seek="${partition_start}" conv=notrunc status=none
dd if="${uboot_board}/idbloader.img" of="${disk}" bs=512 \
    seek="${spl_lba}" conv=notrunc status=none
dd if="${uboot_board}/u-boot.itb" of="${disk}" bs=512 \
    seek="${fit_lba}" conv=notrunc status=none
