# STM32G474 / ARDEP V2

These images are understood by the `stm32g474` and `ardep-v2` machines in the
QEMU tree.  They replace the hand-built firmware that used to be attached to the
`stm32g474-ardep-v2-zephyr-qemu1` release of the QEMU repository.

## Sources

- Zephyr: `v4.4.0` (`684c9e8f32e4373a21098559f748f06915f950c9`)
- ARDEP: https://github.com/mercedes-benz/ardep
  `266e0aa36e10b211ed83aa11ab410ac1f5de233e`
- hal_stm32: `39130f29ae37c1db34095478ca02b6419b70dcdc`
- MCUboot: `ee39e2d694bd827ffd1bebbce2f571a9154e6ec2`
- zephboards: `9443ad0ebe547a140ec54790687ae8b4d4e0cd34`
- iso14229: `50bea701694543c77099ebb82bd76b4919c9b010`

The ARDEP revision pins the west manifest; the Zephyr tree, MCUboot and the
HALs above are the revisions that manifest resolves to.

## Toolchain

- Zephyr SDK `1.0.1`, installed from the `sdk-ng` release assets:
  - `zephyr-sdk-1.0.1_linux-x86_64_minimal.tar.xz`,
    sha256 `ca9bc0ff66fafca1dac9d592a36d953cf16d096a9d09b1c0357f021cf9f6a7eb`
  - `toolchain_gnu_linux-x86_64_arm-zephyr-eabi.tar.xz`,
    sha256 `21b85981cb5a1818d9bc53d82af80f208946ec038b982ff1907287572ed3a634`

## Images

`stm32g474-zephyr-hello.bin`
: The stock Zephyr `hello_world` sample for the `ardep` board, linked at the
  start of flash so the generic `stm32g474` QEMU machine can boot it directly.

`ardep-v2-zephyr-uart.bin`
: The ARDEP `samples/uart` read-eval-print loop, linked at the start of flash.

`ardep-v2-mcuboot-led-flash.bin`
: The ARDEP default sysbuild build of `samples/led`, laid out the way the board
  devicetree spells the flash: MCUboot at 0x0, the signed application in slot 0
  at 0x18000, and the firmware loader in slot 1 at 0x48000.  The rest of the
  512 KiB flash is erased (0xff).

## QEMU differences

`recipe/qemu-hsi16.overlay`
: The generic `stm32g474` machine has no HSE clock input, so the board's
  16 MHz HSE-fed PLL is run from the fixed 16 MHz HSI instead.  The `ardep-v2`
  machine wires the HSE, but the same overlay is used for every image so that
  the hello image behaves identically on both machines.  With the HSE disabled
  the FDCAN kernel clock cannot be selected; the driver logs that at startup
  and the UDS stack reports the CAN device as not ready.  This is expected on
  QEMU, which has no transceivers.

`recipe/qemu-direct.conf`
: Turns MCUboot and the devicetree code-partition offset off for the two
  direct-boot images.

## Reproducing

From the repository root:

```sh
docker buildx bake \
    --file scripts/docker-bake.hcl \
    --file machine/arm/stm32g474/build.hcl \
    release-components
scripts/assemble-machine-images.sh components build
scripts/finalize-machine-images.sh build
scripts/package-machine-images.sh build
```

then boot any of the images through `run.sh`:

```sh
QEMU_EXECUTABLE=$(command -v qemu-system-arm) \
    machine/arm/stm32g474/run.sh stm32g474
QEMU_EXECUTABLE=$(command -v qemu-system-arm) \
    machine/arm/stm32g474/run.sh uart
QEMU_EXECUTABLE=$(command -v qemu-system-arm) \
    machine/arm/stm32g474/run.sh mcuboot
```
