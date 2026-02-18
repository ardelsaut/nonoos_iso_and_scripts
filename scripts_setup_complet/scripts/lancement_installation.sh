#!/bin/bash
set -euo pipefail

for file in /opt/nonoos/2_scripts_format_and_install/*.sh; do
    bash "$file"
done