#!/bin/bash
set -euo pipefail

# Services
systemctl enable NetworkManager
systemctl enable sddm
systemctl enable sshd
