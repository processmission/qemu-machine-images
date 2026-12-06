# MusePi Pro QEMU images

The images target QEMU's `musepi-pro` machine and initialized RAM. They do
not implement the physical board's boot flow.

## Sources

- Buildroot 2026.05 at commit `313414b92c2501a2bc123ffa1b6383dca464de05`,
  using `qemu_riscv64_virt_defconfig` with the local K1 configuration fragment.
- Linux 7.3.7 from kernel.org, SHA256
  `c4cbb90c12f90d59e49320b9ab0b5e7b7de0c15dd56ede5bc0c81ba16b30e59d`.
  The QEMU DTS derives from Linux's `spacemit/k1-musepi-pro.dts` and disables
  unmodelled devices while describing the model's CPU and UART behavior.
- Linux 6.18.34 headers for the Buildroot toolchain, independent of the
  Linux 7.3.7 kernel image.
- SpacemiT OpenSBI commit `fe3b1fbb9a216d23a70988ee516ee60771417a7e`,
  built with `PLATFORM=generic` and the local `k1-qemu_defconfig`. The K1
  patch guards vendor-only CSR and cache operations behind the SpacemiT K1
  platform options, so the generic QEMU firmware does not execute them. A
  separate compiler patch selects GNU C11 for this pinned vendor tree with
  current GCC; the image recipe does not carry the generic trap-handling
  patch.
- The Buildroot BusyBox package and its CPIO filesystem generator.

## Build

From the repository root, use Docker Buildx and assemble the result:

```sh
docker buildx bake --file scripts/docker-bake.hcl \
  --file machine/riscv64/musepi-pro/build.hcl release-components
scripts/assemble-machine-images.sh components output
```

The assembled `output/images` directory contains `Image`, `fw_dynamic.bin`,
`rootfs.cpio`, and `k1-musepi-pro-qemu.dtb`. Buildroot also exports other
build artifacts.

## Run

After a release is published, point the launcher at a QEMU binary with the
MusePi Pro machine model:

```sh
QEMU_EXECUTABLE=/absolute/path/to/qemu-system-riscv64 \
  machine/riscv64/musepi-pro/run.sh
```

QEMU revision `2624e08bfcc04da1f70d919b0337af65e7803c3d` was used to check
the complete locally built image set. Linux 7.3.7 booted, reported eight CPUs,
and entered the BusyBox shell; `uname -a` and a CPU count were also checked.
The local build used verified download-cache copies for Linux headers and Ninja
because the original downloads failed on the local network.

After removing the trap-handling patch, OpenSBI was rebuilt locally and
booted with the same Linux, DTB, and rootfs artifacts. The serial shell
reported Linux 7.3.7 and eight CPUs. This boot check does not exercise every
OpenSBI exception path.
