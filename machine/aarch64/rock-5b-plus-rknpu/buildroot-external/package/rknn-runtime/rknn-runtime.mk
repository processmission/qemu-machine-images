# SPDX-FileCopyrightText: Copyright (c) 2026 Process Mission
# SPDX-License-Identifier: MIT

################################################################################
#
# rknn-runtime
#
################################################################################

RKNN_RUNTIME_VERSION = 2.3.2
RKNN_RUNTIME_SITE = https://raw.githubusercontent.com/airockchip/rknn-toolkit2/42aa1d426c0a9e0869b6374edba009f7208a1926/rknpu2/runtime/Linux/librknn_api/aarch64
RKNN_RUNTIME_SOURCE = librknnrt.so
RKNN_RUNTIME_EXTRA_DOWNLOADS = https://raw.githubusercontent.com/airockchip/rknn-toolkit2/42aa1d426c0a9e0869b6374edba009f7208a1926/rknpu2/runtime/Linux/librknn_api/include/rknn_api.h
RKNN_RUNTIME_LICENSE = Proprietary (Rockchip RKNN Toolkit2 runtime)
RKNN_RUNTIME_INSTALL_STAGING = YES

define RKNN_RUNTIME_EXTRACT_CMDS
	$(INSTALL) -D -m 0644 $(RKNN_RUNTIME_DL_DIR)/librknnrt.so $(@D)/librknnrt.so
	$(INSTALL) -D -m 0644 $(RKNN_RUNTIME_DL_DIR)/rknn_api.h $(@D)/rknn_api.h
endef

define RKNN_RUNTIME_INSTALL_STAGING_CMDS
	$(INSTALL) -D -m 0644 $(@D)/rknn_api.h $(STAGING_DIR)/usr/include/rknn_api.h
	$(INSTALL) -D -m 0755 $(@D)/librknnrt.so $(STAGING_DIR)/usr/lib/librknnrt.so
endef

define RKNN_RUNTIME_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/librknnrt.so $(TARGET_DIR)/opt/yolov8s/lib/librknnrt.so
endef

$(eval $(generic-package))
