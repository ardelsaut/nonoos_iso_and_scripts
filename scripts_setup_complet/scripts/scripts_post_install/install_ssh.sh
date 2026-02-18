#!/bin/bash
set -euo pipefail

echo "=== Étape 1 : Installation de ssh ==="

echo "=== Étape 1 : Vérification des dépendances ==="
if ! pacman -Qs openssh > /dev/null; then
    echo "[!] Installation de archiso..."
    sudo pacman -S --needed --noconfirm openssh
fi

[ ! -d "/etc/ssh/sshd_config.d" ] && sudo mkdir -p "/etc/ssh/sshd_config.d"
sudo tee /etc/ssh/sshd_config.d/10-user-ssh.conf > /dev/null << 'EOF'
PasswordAuthentication yes
PermitRootLogin no
EOF


echo "=== Étape 2 : Configuration de ssh ==="
sudo systemctl enable sshd
sudo systemctl start sshd

echo "=== Étape 3 : Configuration de ssh ==="



