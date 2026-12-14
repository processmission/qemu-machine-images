#!/usr/bin/env python3
#
# SPDX-FileCopyrightText: Copyright The Zephyr Project Contributors
#
# SPDX-License-Identifier: Apache-2.0
"""Compose the ARDEP V2 flash image from the sysbuild domains."""

import sys
from pathlib import Path

#: Flash size of the STM32G474VE.
FLASH_SIZE = 512 * 1024

#: Where the ARDEP board devicetree puts each domain.
LAYOUT = (
    (0x00000, "mcuboot/zephyr/zephyr.bin"),
    (0x18000, "led/zephyr/zephyr.signed.bin"),
    (0x48000, "firmware_loader/zephyr/zephyr.signed.bin"),
)


def main() -> None:
    build = Path(sys.argv[1])
    output = Path(sys.argv[2])

    image = bytearray(b"\xff" * FLASH_SIZE)
    for offset, relative_path in LAYOUT:
        path = build / relative_path
        data = path.read_bytes()
        if offset + len(data) > FLASH_SIZE:
            raise SystemExit(f"{path} does not fit at {offset:#07x}")
        image[offset:offset + len(data)] = data
        print(f"{path.name:20s} @ {offset:#07x}  {len(data):6d} bytes")

    output.write_bytes(image)
    print(f"wrote {output} ({len(image)} bytes)")


if __name__ == "__main__":
    main()
