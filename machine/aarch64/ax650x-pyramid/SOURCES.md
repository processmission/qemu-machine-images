# AX650X Ubuntu image sources

This machine repackages the AX650X Ubuntu 22.04 assets that the QEMU functional
test used to download directly from the `processmission/qemu` release
`ax650x-ubuntu-22.04-qemu1`.

## Assets

| File | Origin | Size |
| --- | --- | --- |
| `Image-5.15.73-axera` | Linux kernel image built for the AX650X platform (Axera 5.15.73 vendor tree) | 25.7 MB |
| `ax650x-ubuntu-22.04-emmc.qcow2` | Ubuntu 22.04.5 LTS eMMC disk image with the twelve-partition AX650X layout | 107.9 MB |

Both files are fetched by the `_blob` builder target, which verifies the
SHA-256 digest listed in `build.hcl` before exporting them under `images/`.

## Digests

```text
9e3dc56e13cb5e786864d3456ceecfe7560d11fd25e9688531f86c0748be9bf8  Image-5.15.73-axera
e362cff67d7358bc434394649f91d0b2424156eb9cd3b518438cf32fe3b9800c  ax650x-ubuntu-22.04-emmc.qcow2
```

## Upstream release

```text
https://github.com/processmission/qemu/releases/tag/ax650x-ubuntu-22.04-qemu1
```

The release was published for the `ax650x-pyramid` QEMU machine. The functional
test `tests/functional/aarch64/test_ax650x_ubuntu.py` consumes the same files,
so the digests above match the values that were previously pinned in that test.

## Build requirements

- `docker buildx bake` with access to `github.com` for the two vendor blobs.
- `zstd` on the host for archive inspection; packaging is handled by the shared
  scripts in `scripts/`.

The `_blob` builder only downloads and verifies the vendor files. No kernel,
root filesystem, or device tree is compiled in this repository, so the build
needs no cross toolchain or vendor SDK.

## Required QEMU support

- `qemu-system-aarch64` built from `processmission/qemu` (or an upstream tree
  that carries the `ax650x-pyramid` machine model, added in QEMU 11.1.0).
- TCG only: the machine has no KVM, HVF, or WHPX support.
- The launcher requires an absolute, executable `QEMU_EXECUTABLE` path.

## Supported launch modes

`linux` (default) boots the kernel image directly with
`root=/dev/mmcblk0p12` on the twelve-partition eMMC image. The recipe has no
firmware boot mode, since the vendor release ships no bootloader or ATF images
that are verified independently of the eMMC content.

## Licensing

- The kernel image is built from the Axera 5.15.73 Linux tree and is covered by
  the GPL-2.0 (kernel) and the licenses of the enabled drivers.
- The Ubuntu 22.04.5 LTS disk image contains Canonical and third-party packages
  under their respective licenses; redistribution follows the Ubuntu image
  licensing terms.

## Reproducibility

The build is a download-and-verify step: `BLOB_URL` points at the vendor
release, `BLOB_SHA256` pins the content, and `BUILD_REVISION` is bumped only
when the recipe changes without changing the build arguments. The archive is
assembled from those verified files, so identical inputs produce identical
`images/` content; the tar members keep the timestamp of the downloaded files.
