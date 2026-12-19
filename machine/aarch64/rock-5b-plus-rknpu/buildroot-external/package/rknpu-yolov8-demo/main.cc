// SPDX-License-Identifier: Apache-2.0
//
// Derived from rknn_model_zoo examples/yolov8/cpp/main.cc
// Copyright (c) 2023 by Rockchip Electronics Co., Ltd. All Rights Reserved.
// Modifications Copyright (c) 2026 Process Mission

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "image_utils.h"
#include "yolov8.h"

int main(int argc, char **argv)
{
    const char *model_path = "model/yolov8.rknn";
    const char *image_path = NULL;

    if (argc == 2) {
        image_path = argv[1];
    } else if (argc == 3 || argc == 4) {
        model_path = argv[1];
        image_path = argv[2];
    } else {
        printf("%s [model_path] <image_path> [label_path]\n", argv[0]);
        return 2;
    }

    image_buffer_t src_image;
    memset(&src_image, 0, sizeof(src_image));

    int ret = read_image(image_path, &src_image);
    if (ret != 0) {
        printf("read_image fail! ret=%d image_path=%s\n", ret, image_path);
        return 1;
    }

    rknn_app_context_t rknn_app_ctx;
    memset(&rknn_app_ctx, 0, sizeof(rknn_app_ctx));

    init_post_process();
    ret = init_yolov8_model(model_path, &rknn_app_ctx);
    if (ret != 0) {
        printf("init_yolov8_model fail! ret=%d model_path=%s\n", ret,
               model_path);
        deinit_post_process();
        if (src_image.virt_addr != NULL) {
            free(src_image.virt_addr);
        }
        return 1;
    }

    object_detect_result_list od_results;
    memset(&od_results, 0, sizeof(od_results));

    ret = inference_yolov8_model(&rknn_app_ctx, &src_image, &od_results);
    if (ret != 0) {
        printf("inference_yolov8_model fail! ret=%d\n", ret);
    } else {
        printf("inference_yolov8_model success!\n");
        printf("Detected objects: %d\n", od_results.count);
        for (int i = 0; i < od_results.count; i++) {
            const object_detect_result *det = &od_results.results[i];
            printf("[%d] %s\n", i + 1, coco_cls_to_name(det->cls_id));
            printf("    Confidence: %.1f%%\n", det->prop * 100);
        }
    }

    int release_ret = release_yolov8_model(&rknn_app_ctx);
    if (release_ret != 0) {
        printf("release_yolov8_model fail! ret=%d\n", release_ret);
    }
    deinit_post_process();
    if (src_image.virt_addr != NULL) {
        free(src_image.virt_addr);
    }

    return (ret == 0 && release_ret == 0) ? 0 : 1;
}
