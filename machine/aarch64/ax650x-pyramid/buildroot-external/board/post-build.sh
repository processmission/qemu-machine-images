#!/usr/bin/env bash
# SPDX-FileCopyrightText: Copyright (c) 2026 Process Mission
# SPDX-License-Identifier: MIT

set -euo pipefail

target_dir="$1"

# Report the guest facts that the QEMU functional test waits for
install -d "${target_dir}/etc/init.d"
cat > "${target_dir}/etc/init.d/S99ax650x" <<'SCRIPT'
#!/bin/sh
#
echo "AX650X_READY=1"
echo "AX650X_CPUS=$(grep -c '^processor' /proc/cpuinfo)"
echo "AX650X_KERNEL=$(uname -r)"
echo "AX650X_ROOT=$(awk '$2 == "/" { print $1, $3 }' /proc/mounts)"
SCRIPT
chmod 0755 "${target_dir}/etc/init.d/S99ax650x"
