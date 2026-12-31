variable "OUTPUT_DIR" {
  default = "components"
}

variable "CACHE_SCOPE" {
  default = "aarch64-rock-5b-plus"
}

variable "BUILD_REVISION" {
  default = "1"
}

group "release-components" {
  targets = ["rock-5b-plus"]
}

target "buildroot" {
  inherits = ["_buildroot"]

  args = {
    BUILDROOT_REF            = "313414b92c2501a2bc123ffa1b6383dca464de05"
    BUILDROOT_DEFCONFIG      = "rock5b_plus_qemu_defconfig"
    BUILDROOT_EXTERNAL_PATHS = "machine/aarch64/rock-5b-plus/buildroot-external"
  }

  cache-from = [
    "type=gha,scope=${CACHE_SCOPE}-buildroot",
  ]

  cache-to = [
    "type=gha,mode=max,scope=${CACHE_SCOPE}-buildroot",
  ]
}

target "linux" {
  inherits = ["_blob"]

  args = {
    BLOB_URL      = "https://github.com/radxa-pkg/linux-rk2312/releases/download/6.1.43-15/linux-image-6.1.43-15-rk2312_6.1.43-15-3176a44da_arm64.deb"
    BLOB_SHA256   = "9d1bc0343a89fc39e44bf1c3f27177ffe60e6f3414ae88ede70332fdf786f86f"
    BLOB_FILENAME = "linux.deb"
  }
}

target "uboot" {
  inherits = ["_blob"]

  args = {
    BLOB_URL      = "https://github.com/radxa-pkg/u-boot-rknext/releases/download/2017.09-33/u-boot-rknext_2017.09-33-f73b1ee_arm64.deb"
    BLOB_SHA256   = "2545d3f41f5008010bc88e58f2edbfde52023de999250aadfcca07b7adda1743"
    BLOB_FILENAME = "uboot.deb"
  }
}

target "rock-5b-plus" {
  context    = "machine/aarch64/rock-5b-plus"
  dockerfile = "Dockerfile.images"
  target     = "export"

  contexts = {
    rootfs = "target:buildroot"
    kernel = "target:linux"
    boot   = "target:uboot"
  }

  output = [
    "type=local,dest=${OUTPUT_DIR}/rock-5b-plus",
  ]
}
