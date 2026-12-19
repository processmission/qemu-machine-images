# SPDX-License-Identifier: Apache-2.0
# Derived from rknn_model_zoo examples/yolov8/cpp/CMakeLists.txt
# Copyright (c) 2023 by Rockchip Electronics Co., Ltd. All Rights Reserved.

cmake_minimum_required(VERSION 3.15)

project(rknn_yolov8_image C CXX)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_path(RKNN_INCLUDE_DIR rknn_api.h REQUIRED)
find_library(RKNN_LIBRARY NAMES rknnrt REQUIRED)
find_path(TURBOJPEG_INCLUDE_DIR turbojpeg.h REQUIRED)
find_library(TURBOJPEG_LIBRARY NAMES turbojpeg REQUIRED)

add_executable(rknn_yolov8_image
    cpp/main.cc
    cpp/postprocess.cc
    cpp/rknpu2/yolov8.cc
    utils/file_utils.c
    utils/image_utils.c
)

target_compile_definitions(rknn_yolov8_image PRIVATE DISABLE_RGA)
target_include_directories(rknn_yolov8_image PRIVATE
    cpp
    utils
    third_party/stb_image
    ${RKNN_INCLUDE_DIR}
    ${TURBOJPEG_INCLUDE_DIR}
)
target_link_libraries(rknn_yolov8_image PRIVATE
    ${TURBOJPEG_LIBRARY}
    ${RKNN_LIBRARY}
    dl
    m
    pthread
)
set_target_properties(rknn_yolov8_image PROPERTIES
    BUILD_WITH_INSTALL_RPATH TRUE
    INSTALL_RPATH "$ORIGIN/lib"
)
