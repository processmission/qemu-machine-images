# SPDX-FileCopyrightText: Copyright (c) 2026 Process Mission
# SPDX-License-Identifier: MIT

################################################################################
#
# rknpu-yolov8-demo
#
################################################################################

RKNPU_YOLOV8_DEMO_VERSION = bad6c7334531becaf90a561988519b7bec34d0ab
RKNPU_YOLOV8_DEMO_SOURCE =
RKNPU_YOLOV8_DEMO_SITE = https://raw.githubusercontent.com/airockchip/rknn_model_zoo/$(RKNPU_YOLOV8_DEMO_VERSION)
RKNPU_YOLOV8_DEMO_EXTRA_DOWNLOADS = \
	$(RKNPU_YOLOV8_DEMO_SITE)/examples/yolov8/cpp/postprocess.cc \
	$(RKNPU_YOLOV8_DEMO_SITE)/examples/yolov8/cpp/postprocess.h \
	$(RKNPU_YOLOV8_DEMO_SITE)/examples/yolov8/cpp/yolov8.h \
	$(RKNPU_YOLOV8_DEMO_SITE)/examples/yolov8/cpp/rknpu2/yolov8.cc \
	$(RKNPU_YOLOV8_DEMO_SITE)/utils/common.h \
	$(RKNPU_YOLOV8_DEMO_SITE)/utils/file_utils.c \
	$(RKNPU_YOLOV8_DEMO_SITE)/utils/file_utils.h \
	$(RKNPU_YOLOV8_DEMO_SITE)/utils/image_utils.c \
	$(RKNPU_YOLOV8_DEMO_SITE)/utils/image_utils.h \
	$(RKNPU_YOLOV8_DEMO_SITE)/3rdparty/stb_image/stb_image.h \
	$(RKNPU_YOLOV8_DEMO_SITE)/3rdparty/stb_image/stb_image_write.h \
	$(RKNPU_YOLOV8_DEMO_SITE)/examples/yolov8/model/coco_80_labels_list.txt
RKNPU_YOLOV8_DEMO_LICENSE = Apache-2.0 (Rockchip RKNN Model Zoo), GPL-2.0-or-later or Unlicense (stb_image)
RKNPU_YOLOV8_DEMO_DEPENDENCIES = jpeg-turbo rknn-runtime

define RKNPU_YOLOV8_DEMO_EXTRACT_CMDS
	mkdir -p $(@D)/cpp/rknpu2 $(@D)/utils $(@D)/third_party/stb_image
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/postprocess.cc $(@D)/cpp/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/postprocess.h $(@D)/cpp/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/yolov8.h $(@D)/cpp/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/yolov8.cc $(@D)/cpp/rknpu2/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/common.h $(@D)/utils/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/file_utils.c $(@D)/utils/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/file_utils.h $(@D)/utils/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/image_utils.c $(@D)/utils/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/image_utils.h $(@D)/utils/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/stb_image.h $(@D)/third_party/stb_image/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/stb_image_write.h $(@D)/third_party/stb_image/
	$(INSTALL) -m 0644 $(RKNPU_YOLOV8_DEMO_DL_DIR)/coco_80_labels_list.txt $(@D)/
	$(INSTALL) -m 0644 $(BR2_EXTERNAL_ROCK5B_RKNPU_QEMU_PATH)/package/rknpu-yolov8-demo/main.cc $(@D)/cpp/
	$(INSTALL) -m 0644 $(BR2_EXTERNAL_ROCK5B_RKNPU_QEMU_PATH)/package/rknpu-yolov8-demo/CMakeLists.txt $(@D)/
endef

define RKNPU_YOLOV8_DEMO_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/rknn_yolov8_image $(TARGET_DIR)/opt/yolov8s/rknn_yolov8_image
	$(INSTALL) -D -m 0644 $(@D)/coco_80_labels_list.txt $(TARGET_DIR)/opt/yolov8s/model/coco_80_labels_list.txt
endef

$(eval $(cmake-package))
