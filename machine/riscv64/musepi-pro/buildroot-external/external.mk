# Install the generic OpenSBI configuration before its build.
define MUSEPI_PRO_QEMU_INSTALL_OPENSBI_CONFIG
	$(INSTALL) -m 0644 $(BR2_EXTERNAL_MUSEPI_PRO_QEMU_PATH)/board/opensbi-qemu_defconfig \
		$(@D)/platform/generic/configs/k1-qemu_defconfig
endef
OPENSBI_POST_PATCH_HOOKS += MUSEPI_PRO_QEMU_INSTALL_OPENSBI_CONFIG
