# ROCK 5B+ Linux and firmware images

The default `direct` mode loads the Linux kernel, device tree and BusyBox
initramfs through QEMU. In `firmware` mode, U-Boot reads the same three
files from a virtual SD card using `/boot/extlinux/extlinux.conf`.
Both modes use one CPU, 1 GiB of RAM and the UART2 console at 1500000 baud.

Buildroot builds the initramfs. The image container adapts the Radxa
device tree for QEMU and assembles the SD card from the verified Linux
and U-Boot packages. See [SOURCES.md](SOURCES.md) for the inputs and
SD card layout.

## Build and package

Run from the repository root on Linux with Docker Buildx, GNU coreutils,
GNU tar, `zstd`, `curl` and `sgdisk` available. The container provides the
package extraction, device tree and ext4 tools.
Use a fresh build directory so the assembly step starts with empty output.

```sh
machine=machine/aarch64/rock-5b-plus
mkdir -p .cache
build=$(mktemp -d .cache/rock-5b-plus.XXXXXX)
OUTPUT_DIR="$build/components" docker buildx bake \
  --file scripts/docker-bake.hcl \
  --file "$machine/build.hcl" \
  --set '*.cache-from=' --set '*.cache-to=' release-components
scripts/assemble-machine-images.sh "$build/components" "$build/output"
scripts/finalize-machine-images.sh "$machine" "$build/output/images"
scripts/package-machine-images.sh "$machine/machine.conf" \
  "$build/output" dist "v$(cat VERSION)"
```

## Run

Use a QEMU binary with the `rock-5b-plus` machine and SD firmware boot
support. To use the archive and checksum in the local `dist` directory,
run each mode separately from the repository root.

```sh
export QEMU_EXECUTABLE=/absolute/path/to/qemu-system-aarch64
export QEMU_MACHINE_IMAGES_RELEASE_BASE_URL="file://$PWD/dist"
machine/aarch64/rock-5b-plus/run.sh direct
machine/aarch64/rock-5b-plus/run.sh firmware
```

Firmware boot prints the U-Boot banner before starting Linux. Both modes
print `Machine model: Radxa ROCK 5B+` and start a shell from the initramfs.
At the `~ #` prompt, run `uname -r` to verify `6.1.43-15-rk2312`.
