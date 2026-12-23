# SPDX-FileCopyrightText: Copyright (c) 2026 Process Mission
# SPDX-License-Identifier: MIT

# Ship the kernel configuration next to the images so a release can be
# audited without rebuilding it
define AX650X_PYRAMID_QEMU_INSTALL_KERNEL_METADATA
	$(INSTALL) -m 0644 $(@D)/.config $(BINARIES_DIR)/kernel.config
	printf 'linux-%s+axera-bsp\n' '$(LINUX_VERSION)' \
		> $(BINARIES_DIR)/kernel-revision.txt
endef
LINUX_POST_INSTALL_IMAGES_HOOKS += AX650X_PYRAMID_QEMU_INSTALL_KERNEL_METADATA
