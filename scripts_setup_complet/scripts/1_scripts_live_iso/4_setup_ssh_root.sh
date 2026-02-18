#!/bin/bash
set -euo pipefail

# --- Charger la config partagée ---
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$HERE/config.sh"



echo -e "\n=== Ajout du support ssh a root ==="

[ ! -d "$CUSTOM_PROFILE/airootfs/root/" ] && mkdir -p "$CUSTOM_PROFILE/airootfs/root/"
[ ! -d "$CUSTOM_PROFILE/airootfs/root/" ] && mkdir -p "${CUSTOM_PROFILE}/airootfs/etc/systemd/system" 
[ ! -d "$CUSTOM_PROFILE/airootfs/root/" ] && mkdir -p "${CUSTOM_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants"
[ ! -d "$CUSTOM_PROFILE/airootfs/root/" ] && mkdir -p "${CUSTOM_PROFILE}/airootfs/etc/ssh"

ln -sf /usr/lib/systemd/system/sshd.service \
  "${CUSTOM_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/sshd.service"

cat > "${CUSTOM_PROFILE}/airootfs/etc/ssh/sshd_config.d/10-root-login.conf" << 'EOF'
PermitRootLogin yes
PasswordAuthentication yes
EOF

cat > "${CUSTOM_PROFILE}/airootfs/etc/systemd/system/set-root-password.service" << 'EOF'
[Unit]
Description=Set root password for live ISO
After=sshd.service

[Service]
Type=oneshot
ExecStart=/bin/sh -c 'echo "root:nono" | chpasswd'
ExecStartPost=/bin/systemctl disable set-root-password.service

[Install]
WantedBy=multi-user.target
EOF

ln -sf /etc/systemd/system/set-root-password.service \
  "${CUSTOM_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/set-root-password.service"



echo -e "[+] Ajout du support ssh pour root effetue"