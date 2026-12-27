# AX650X Pyramid image sources

Everything in the release archive is compiled from source inside the Buildroot
container: the Linux kernel, the device drivers, the root filesystem and the
eMMC disk image. No prebuilt vendor binary is downloaded.

## Kernel

| Input | Origin |
| --- | --- |
| `linux-5.15.73.tar.gz` | <https://cdn.kernel.org/pub/linux/kernel/v5.x/linux-5.15.73.tar.gz> |
| `0001-linux-5.15.73-axera.patch` | Axera AX650X BSP (drivers, defconfigs, board DTS) |
| `0002-linux-5.15.73-osal.patch` | Axera OSAL sources and the `drivers/soc/axera/Makefile` fix-up |
| `0006-linux-5.15.73-axera_thermal.patch` | `drivers/thermal/axera_thermal.c` |

The three patches are fetched from the public M5Stack kernel tree
`dianjixz/module_650_linux`, pinned at commit
`31658f267782bb26cffab7ac499c9b4e9b825315`:

```text
https://github.com/dianjixz/module_650_linux/tree/31658f267782bb26cffab7ac499c9b4e9b825315/patches
```

That tree is the only public source for the 5.15.73 Axera BSP. The vendor
repositories `AXERA-TECH/ax650n_bsp_sdk` and `AXERA-TECH/ax620e_bsp_sdk` publish
the application and media layers only, and the split archives in
`Coasia-Technical-Support/AX650N_SDK` are third-party repackagings.

Patch `0001` adds the drivers that the machine model advertises in its device
tree, so the rebuilt kernel drives the emulated hardware without any vendor
binary:

| Compatible | Driver |
| --- | --- |
| `axera,ax-apb-uart` | `drivers/tty/serial/8250/8250_axera.c` |
| `axera,sdhc-ax650` | `drivers/mmc/host/sdhci-ax650.c` |
| `axera,dwmac-4.10a` | `drivers/net/ethernet/stmicro/stmmac/dwmac-axera.c` |
| `axera,ax650x-*` | `drivers/clk/axera/clk-ax650x.c`, `drivers/soc/axera/*` |

The board specific patches of that tree (`0004` audio codecs, `0005` fan
control, `0007` M5Stack DTS entries, `0008` board ids) are not applied: they
describe the physical AI Pyramid board and are not needed by the machine model,
which generates its own device tree.

Build options are `arch/arm64/configs/axera_AX650A_emmc_defconfig` from patch
`0001`, plus `board/linux.fragment`, which drops `CONFIG_DEBUG_INFO`. The tarball
and the three patches are pinned by SHA-256 in `patches/linux/linux.hash`;
`patches/linux-headers/linux-headers.hash` carries the same list because
Buildroot downloads the kernel sources once for the toolchain headers as well,
and `BR2_DOWNLOAD_FORCE_CHECK_HASHES=y` rejects a download whose digest does not
match.

## Root filesystem

Built by upstream Buildroot at commit
`313414b92c2501a2bc123ffa1b6383dca464de05` from the `ax650x_pyramid_defconfig`
in this machine directory. The default Buildroot userland (busybox, musl) is
used; `board/post-build.sh` only adds an init script that prints the
`AX650X_*` markers consumed by the QEMU functional test.

## eMMC image

`board/genimage.cfg` wraps the ext4 root filesystem in a single-partition GPT
disk image, `ax650x-pyramid.img`, sized to 512 MiB because the machine model only
accepts an eMMC device whose size is a power of two. `POWER_OF_TWO_IMAGES` in
`machine.conf` lets the shared finalizer validate that constraint. The kernel boots from the QEMU generated
device tree with `root=/dev/mmcblk0p1`; no bootloader, ATF, OPTEE, recovery or
parameter partitions are involved, so none of them are built.

## Licensing

- The Linux kernel and the Axera BSP drivers are GPL-2.0. Some Axera sources
  carry a vendor copyright notice; they are downloaded at build time and are
  not redistributed from this repository.
- Buildroot and the busybox userland are GPL-2.0 and remain under their own
  licenses.

## Reproducibility

The kernel tarball URL and the patch commit are pinned, `BUILDROOT_REF` pins
the Buildroot revision, `BR2_REPRODUCIBLE=y` normalises file timestamps and
`BR2_DOWNLOAD_FORCE_CHECK_HASHES=y` rejects any input whose SHA-256 does not
match the hash files, so rebuilding produces the same kernel and the same
`kernel.config`. The ext4 filesystem inside `ax650x-pyramid.img` still gets a
random UUID from `mkfs.ext4`, and the release archive stores the wall-clock
modification time of the images, so the archive digest is taken from the
published artifact rather than predicted from a local build. Bump
`BUILD_REVISION` when the recipe changes without changing the build inputs.
