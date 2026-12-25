variable "OUTPUT_DIR" {
  default = "components"
}

variable "CACHE_SCOPE" {
  default = "aarch64-ax650x-pyramid"
}

variable "BUILD_REVISION" {
  default = "1"
}

group "release-components" {
  targets = ["kernel", "emmc"]
}

target "kernel" {
  inherits = ["_blob"]

  args = {
    BLOB_URL      = "https://github.com/processmission/qemu/releases/download/ax650x-ubuntu-22.04-qemu1/Image-5.15.73-axera"
    BLOB_SHA256   = "9e3dc56e13cb5e786864d3456ceecfe7560d11fd25e9688531f86c0748be9bf8"
    BLOB_FILENAME = "Image-5.15.73-axera"
  }

  output = [
    "type=local,dest=${OUTPUT_DIR}/kernel",
  ]

  cache-from = [
    "type=gha,scope=${CACHE_SCOPE}-kernel",
  ]

  cache-to = [
    "type=gha,mode=max,scope=${CACHE_SCOPE}-kernel",
  ]
}

target "emmc" {
  inherits = ["_blob"]

  args = {
    BLOB_URL      = "https://github.com/processmission/qemu/releases/download/ax650x-ubuntu-22.04-qemu1/ax650x-ubuntu-22.04-emmc.qcow2"
    BLOB_SHA256   = "e362cff67d7358bc434394649f91d0b2424156eb9cd3b518438cf32fe3b9800c"
    BLOB_FILENAME = "ax650x-ubuntu-22.04-emmc.qcow2"
  }

  output = [
    "type=local,dest=${OUTPUT_DIR}/emmc",
  ]

  cache-from = [
    "type=gha,scope=${CACHE_SCOPE}-emmc",
  ]

  cache-to = [
    "type=gha,mode=max,scope=${CACHE_SCOPE}-emmc",
  ]
}
