#!/usr/bin/env bash
# SPDX-License-Identifier: MIT

set -euo pipefail

dtb="$1"

# Keep the Radxa nodes used by the single-CPU serial boot test. U-Boot
# updates both display reservations before handing the tree to Linux.
prune_children() {
    local parent=$1 child
    shift
    local children
    local -a remove=()
    children="$(fdtget -l "$dtb" "$parent")"
    while read -r child; do
        case " $* " in
            *" $child "*) ;;
            *) remove+=("${parent%/}/$child") ;;
        esac
    done <<< "$children"
    if (( ${#remove[@]} )); then
        fdtput -r "$dtb" "${remove[@]}"
    fi
}

uart=/serial@feb50000
gic=/interrupt-controller@fe600000
prune_children / cpus psci timer "${gic#/}" "${uart#/}" reserved-memory
prune_children /cpus cpu@0
prune_children "$gic"
prune_children /reserved-memory drm-logo@00000000 drm-cubic-lut@00000000

# Drop references to the board's power, clock, DMA and pin controllers.
fdtput -d "$dtb" /cpus/cpu@0 clocks operating-points-v2 cpu-idle-states \
    next-level-cache cpu-supply mem-supply
fdtput -d "$dtb" "$uart" clocks clock-names dmas pinctrl-names pinctrl-0
fdtput -t s "$dtb" "$uart" status okay
fdtput -t u "$dtb" "$uart" clock-frequency 24000000
fdtput -p -t s "$dtb" /aliases serial2 "$uart"
fdtput -p -t s "$dtb" /chosen stdout-path serial2:1500000n8

# U-Boot looks up these placeholders by compatible. Linux should skip
# the zero-sized reservations on a headless guest.
fdtput -t s "$dtb" /reserved-memory/drm-logo@00000000 status disabled
fdtput -t s "$dtb" /reserved-memory/drm-cubic-lut@00000000 status disabled

# Radxa U-Boot fills in the vendor storage buffer before booting Linux.
# Direct boot has no such buffer, so leave the node without a reg property.
vendor=/reserved-memory/vendor-storage
fdtput -p -t s "$dtb" "$vendor" compatible rockchip,vendor-storage-rm
fdtput "$dtb" "$vendor" no-map
