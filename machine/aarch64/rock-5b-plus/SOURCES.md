# ROCK 5B+ sources and image layout

The shared builder uses Buildroot `2026.05` at commit
`313414b92c2501a2bc123ffa1b6383dca464de05` with the Bootlin AArch64
glibc stable toolchain. The external tree supplies
`rock5b_plus_qemu_defconfig` and the root filesystem overlay.
Buildroot produces the BusyBox initramfs, `rootfs.cpio.gz`.
The initramfs runs `/init` and starts a BusyBox shell.

## Radxa packages

The `linux` and `uboot` targets verify the package SHA-256 digests in
[build.hcl](build.hcl) before [Dockerfile.images](Dockerfile.images)
extracts the files.

- [Linux 6.1.43-15][linux] supplies `/boot/vmlinuz-6.1.43-15-rk2312`.
  The builder decompresses it to `Image`. The kernel SHA-256 digest is
  `356a9085a1bc5144aeb19c7eb0bb21ab446ad26d24074e55be0b5c901b64510a`.
- [U-Boot 2017.09-33][uboot] supplies `idbloader.img` and `u-boot.itb`
  under `/usr/lib/u-boot/rock-5b-plus/`.

## Device tree

[adapt-dtb.sh](adapt-dtb.sh) starts from the Radxa Linux package's
`rockchip/rk3588-rock-5b-plus.dtb`. It keeps CPU0, PSCI, the timer,
the GIC and UART2 for the single-CPU guest. UART2 uses a fixed 24 MHz
clock and the serial console runs at 1500000 baud. QEMU supplies the
direct boot memory map and U-Boot describes RAM for firmware boot.

U-Boot looks up the display reservations by compatible string. They
remain disabled for the headless Linux guest. The vendor storage node
lets U-Boot provide the buffer address and size when booting from SD.
Both modes use the resulting `rock-5b-plus.dtb`.

## SD card layout

The 128 MiB `rock-5b-plus-linux.raw` image uses 512-byte sectors.

| Start LBA | Offset | Contents |
| --- | --- | --- |
| 64 | 32 KiB | Rockchip loader (`idbloader.img`) |
| 16384 | 8 MiB | U-Boot FIT (`u-boot.itb`) |
| 32768 | 16 MiB | 96 MiB ext4 boot partition |

U-Boot reads `/boot/extlinux/extlinux.conf` from the GPT partition and
loads `/boot/Image`, `/boot/initramfs.cpio.gz` and
`/boot/dtb/rockchip/rk3588-rock-5b-plus.dtb`. Linux uses the initramfs
as its root filesystem.

[linux]: https://github.com/radxa-pkg/linux-rk2312/releases/download/6.1.43-15/linux-image-6.1.43-15-rk2312_6.1.43-15-3176a44da_arm64.deb
[uboot]: https://github.com/radxa-pkg/u-boot-rknext/releases/download/2017.09-33/u-boot-rknext_2017.09-33-f73b1ee_arm64.deb
