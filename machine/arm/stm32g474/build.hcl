variable "OUTPUT_DIR" {
  default = "components"
}

variable "CACHE_SCOPE" {
  default = "arm-stm32g474"
}

variable "BUILD_REVISION" {
  default = "1"
}

group "release-components" {
  targets = ["zephyr"]
}

target "zephyr" {
  context    = "."
  dockerfile = "machine/arm/stm32g474/Dockerfile.zephyr"
  target     = "export"

  output = [
    "type=local,dest=${OUTPUT_DIR}/zephyr",
  ]

  cache-from = [
    "type=gha,scope=${CACHE_SCOPE}-zephyr",
  ]

  cache-to = [
    "type=gha,mode=max,scope=${CACHE_SCOPE}-zephyr",
  ]
}
