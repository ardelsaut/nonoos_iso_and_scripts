#!/bin/bash
set -euo pipefail

# Configuration Locale
ln -sf /usr/share/zoneinfo/Europe/Madrid /etc/localtime
hwclock --systohc

mkdir -p /etc/X11/xorg.conf.d
cat <<KEYBOARD_EOF > /etc/X11/xorg.conf.d/00-keyboard.conf
Section "InputClass"
        Identifier "system-keyboard"
        MatchIsKeyboard "on"
        Option "XkbLayout" "es"
EndSection
KEYBOARD_EOF

echo "fr_FR.UTF-8 UTF-8" >> /etc/locale.gen
locale-gen
echo "LANG=fr_FR.UTF-8" > /etc/locale.conf
echo "nonoos" > /etc/hostname
