# ROCK 5B+ RKNPU YOLOv8s sources and hardware contract

The recipe builds the RK3588 RKNPU YOLOv8s functional test images for the
QEMU `rock-5b-plus,rknpu=on` machine with Buildroot 2026.05
(`313414b92c2501a2bc123ffa1b6383dca464de05`) and a local br2-external tree.

## Sources

| Component | Source | Revision / digest |
|---|---|---|
| Buildroot | upstream `buildroot/buildroot` | `313414b92c2501a2bc123ffa1b6383dca464de05` (2026.05) |
| Linux kernel | `rockchip-linux/kernel` | `842bce76694b98a0ca80e4f8f2bb6afc5de463dd` (Merge tag `v6.1.43`), archive SHA-256 `00e9ca2f524a2eabaa65945f1245ad03d38f19a7c3a1ea25cc51f5510d2bd42c` |
| Kernel configuration | validated Orange Pi Jammy 1.2.0 `6.1.43-rockchip-rk3588` config | `board/linux.config`; base config SHA-256 `ece10db9b7148bf09838d4d2fcafb223d5ef76d5c54434aaaa40249218b45f28`, with `CONFIG_LOCALVERSION="-rockchip-rk3588"` |
| Buildroot toolchain | GCC 13.4.0, glibc, Linux 6.1 headers | built by Buildroot |
| RKNN runtime | `airockchip/rknn-toolkit2` v2.3.2 (`42aa1d426c0a9e0869b6374edba009f7208a1926`), `rknpu2/runtime/Linux/librknn_api/aarch64/librknnrt.so` | SHA-256 `d31fc19c85b85f6091b2bd0f6af9d962d5264a4e410bfb536402ec92bac738e8` |
| RKNN API header | `airockchip/rknn-toolkit2` v2.3.2, `rknpu2/runtime/Linux/rknn_api.h` | SHA-256 `c48e11a6f41b451a5fd1e4ad774ea60252d3d94f78bee9b21ea3d21b21deba9a` |
| YOLOv8 demo | `airockchip/rknn_model_zoo` v2.3.2 (`bad6c7334531becaf90a561988519b7bec34d0ab`), `examples/yolov8/cpp` and `utils` sources | digests in `package/rknpu-yolov8-demo/rknpu-yolov8-demo.hash` |
| JPEG codec | Buildroot `jpeg-turbo` 3.1.4.1 | built by Buildroot |
| Model | `yolov8.rknn` for RK3588 | SHA-256 `e2e7b8aafcab7c02447fd5564532fde646c5a8344409be2f4740ac874dc067ae` |

The Linux source tree supplies the Rockchip BSP kernel and RKNPU driver. The
kernel configuration is the validated configuration extracted from the
previous Orange Pi 1.2.0 kernel image, with the local version string selected
through `CONFIG_LOCALVERSION` instead of the Orange Pi build scripts.

The demo package downloads the pinned Rockchip RKNN Model Zoo source files,
applies a local patch that keeps the RGA code behind `DISABLE_RGA`, and adds
the test `main.cc` derived from the model zoo example. Buildroot's
`jpeg-turbo` package provides the TurboJPEG library used to decode and encode
images.

The RKNN model is retained as a binary input under the rootfs overlay. It was
compiled for RK3588 with RKNN Toolkit2 2.3.0 (compiler
`c949ad889d@2024-11-07`) from the RKNN Model Zoo optimized `yolov8s.onnx`
model (SHA-256 `927da9dc878f5c1bc86471806a92e37d0df7fef782cb2164962691d871848b2e`).
The quantization calibration set and exact toolkit environment are not
recorded, and RKNN Toolkit2 conversion output varies between runs, so the
validated model is kept as a recipe input.

## Contents and provenance

The initramfs contains BusyBox, glibc and the RKNPU test payload under
`/opt/yolov8s/`:

- `lib/librknnrt.so`: Rockchip RKNN Runtime v2.3.2 (proprietary Rockchip
  license, see the `rknn-toolkit2` `LICENSE` statement);
- `rknn_yolov8_image`: the YOLOv8 image detection demo built from RKNN Model
  Zoo v2.3.2 sources (Apache-2.0), with the local test harness output;
- `model/yolov8.rknn`: the YOLOv8s RKNN model retained as a binary input;
- `model/coco_80_labels_list.txt`, `validation/tennis-ball-close.jpg` and
  `/etc/init.d/S99rknpu-yolov8s` from the recipe and RKNN Model Zoo.

The RKNN runtime, model and Ultralytics YOLOv8 weights remain subject to their
respective upstream licenses (Rockchip RKNN Toolkit2 and the Ultralytics
YOLOv8 license).

## Hardware contract

The recipe boots the QEMU `rock-5b-plus` machine with the `rknpu=on` option
through the direct Linux boot path:

- `-machine rock-5b-plus,rknpu=on -smp 8 -m 2G`
- `-kernel Image -initrd rootfs.cpio.gz`, no explicit DTB
- console `ttyS2` (UART at `0xfeb50000`, 1500000 8N1)
- kernel command line:
  `console=ttyS2,1500000n8 earlycon=uart8250,mmio32,0xfeb50000,1500000n8 rdinit=/init`

The test expects `RK3588-RKNPU-YOLOV8S-TEST starting`,
`model input num: 1, output num: 9`,
`inference_yolov8_model success!`, `Detected objects: 1`,
`[1] sports ball`, a `Confidence:` percentage, and
`RK3588-RKNPU-YOLOV8S-TEST exit=0`.

## Build and package

Run from the repository root with Docker Buildx, GNU coreutils, GNU tar,
and `zstd` available:

```sh
OUTPUT_DIR=.cache/rock-5b-plus-rknpu/components docker buildx bake \
  --file scripts/docker-bake.hcl \
  --file machine/aarch64/rock-5b-plus-rknpu/build.hcl \
  --set '*.cache-from=' --set '*.cache-to=' release-components
scripts/assemble-machine-images.sh .cache/rock-5b-plus-rknpu/components .cache/rock-5b-plus-rknpu/output
scripts/finalize-machine-images.sh machine/aarch64/rock-5b-plus-rknpu .cache/rock-5b-plus-rknpu/output/images
scripts/package-machine-images.sh \
  machine/aarch64/rock-5b-plus-rknpu/machine.conf .cache/rock-5b-plus-rknpu/output dist "v$(cat VERSION)"
```

To run a locally packaged image, point `QEMU_EXECUTABLE` at a
`qemu-system-aarch64` and `QEMU_MACHINE_IMAGES_RELEASE_BASE_URL` at the
`dist` directory:

```sh
QEMU_EXECUTABLE=/absolute/path/to/qemu-system-aarch64 \
QEMU_MACHINE_IMAGES_RELEASE_BASE_URL="file://$(pwd)/dist" \
  machine/aarch64/rock-5b-plus-rknpu/run.sh
```
