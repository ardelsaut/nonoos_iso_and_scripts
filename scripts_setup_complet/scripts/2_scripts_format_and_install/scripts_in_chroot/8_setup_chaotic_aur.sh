#!/bin/bash
set -euo pipefail

echo "[+] Setting up Chaotic-AUR..."

# -------------------------------------------------
# 1. Initialisation keyring propre
# -------------------------------------------------
echo "[+] Initialisation keyring..."
pacman-key --init
pacman-key --populate archlinux
pacman -Sy --noconfirm archlinux-keyring

# -------------------------------------------------
# 2. Installer chaotic-keyring SANS vérification
#    (seulement pour bootstrap)
# -------------------------------------------------
echo "[+] Bootstrap Chaotic keyring..."

pacman -U --noconfirm --needed --config <(sed 's/^SigLevel.*/SigLevel = Never/' /etc/pacman.conf) \
  https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst \
  https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst

# -------------------------------------------------
# 3. Activer le repo proprement
# -------------------------------------------------
if ! grep -q "\[chaotic-aur\]" /etc/pacman.conf; then
cat >> /etc/pacman.conf <<'EOF'

[chaotic-aur]
SigLevel = Required DatabaseOptional
Include = /etc/pacman.d/chaotic-mirrorlist
EOF
fi

# -------------------------------------------------
# 4. Sync normal avec vérification active
# -------------------------------------------------
echo "[+] Synchronisation sécurisée..."
pacman -Sy

echo "[+] Chaotic-AUR activé."

# -------------------------------------------------
# 5. Installation des paquets
# -------------------------------------------------


CHAOTIC_PACKAGES=(
    bibata-cursor-theme
    birdtray
    bridge-utils
    chaotic-keyring
    chaotic-mirrorlist
    clapgrep
    heroic-games-launcher-bin
    nordic-darker-theme
    ocenaudio-bin
    paru
    phonon-qt6-mpv
    protonup-qt
    python-inputs
    python-steam
    snapper-gui-git
    synology-drive
    vscodium
    vscodium-marketplace
    zapzap
    zramswap
)
for pkg in "${CHAOTIC_PACKAGES[@]}"; do
    pacman -S --noconfirm $pkg
done