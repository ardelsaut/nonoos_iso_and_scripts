#!/bin/bash
set -euo pipefail

# --- Paths ---
WORKING_DIR="/tmp/arch_iso_factory"
# shellcheck disable=SC2034
PROFILE_SRC="/usr/share/archiso/configs/releng"

CUSTOM_PROFILE="$WORKING_DIR/custom_profile"
# shellcheck disable=SC2034
OUT_DIR="$WORKING_DIR/out"
# shellcheck disable=SC2034
WORK_DIR="$WORKING_DIR/work"

# shellcheck disable=SC2034
MOTD_FILE="$CUSTOM_PROFILE/airootfs/etc/motd"
