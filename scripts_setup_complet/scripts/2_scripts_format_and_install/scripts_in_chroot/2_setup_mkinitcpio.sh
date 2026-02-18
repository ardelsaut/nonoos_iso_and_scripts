#!/bin/bash
set -euo pipefail

echo "[+] Correcting mkinitcpio preset files..."
# Ensure the standard linux preset uses the main config
if [[ -f "/etc/mkinitcpio.d/linux.preset" ]]; then
    echo "[+] Checking/Correcting preset file /etc/mkinitcpio.d/linux.preset..."
    # Ensure config lines point to the standard file
    sed -i 's|^#\?\(ALL_config=\).*|\1"/etc/mkinitcpio.conf"|' "/etc/mkinitcpio.d/linux.preset"
    sed -i 's|^#\?\(default_config=\).*|\1"/etc/mkinitcpio.conf"|' "/etc/mkinitcpio.d/linux.preset" || true
    sed -i 's|^#\?\(fallback_config=\).*|\1"/etc/mkinitcpio.conf"|' "/etc/mkinitcpio.d/linux.preset" || true
    # Ensure it doesn't reference archiso.conf
    sed -i 's|/etc/mkinitcpio.conf.d/archiso.conf|/etc/mkinitcpio.conf|g' "/etc/mkinitcpio.d/linux.preset"
    # Make sure standard presets are active if the line exists
    sed -i '/^PRESETS=/s/.*/PRESETS=("default" "fallback")/' "/etc/mkinitcpio.d/linux.preset" || true
fi

# Overwrite linux-lts.preset with standard configuration if linux-lts kernel is installed
# Assumes linux-lts kernel exists if /boot/vmlinuz-linux-lts is present
if [[ -f "/boot/vmlinuz-linux-lts" ]]; then
    echo "[+] Ensuring standard configuration for /etc/mkinitcpio.d/linux-lts.preset..."
    cat > "/etc/mkinitcpio.d/linux-lts.preset" << 'LTS_PRESET_CONTENT'
# mkinitcpio preset file for the 'linux-lts' package
# Standard Version Ensured by Script
ALL_config="/etc/mkinitcpio.conf"
ALL_kver="/boot/vmlinuz-linux-lts"
PRESETS=('default' 'fallback')
default_image="/boot/initramfs-linux-lts.img"
fallback_image="/boot/initramfs-linux-lts-fallback.img"
fallback_options="-S autodetect"
LTS_PRESET_CONTENT
    chmod 644 /etc/mkinitcpio.d/linux-lts.preset
else
    echo "[!] Info: LTS kernel not found (/boot/vmlinuz-linux-lts), removing LTS preset if it exists."
    rm -f /etc/mkinitcpio.d/linux-lts.preset
fi

# Remove any other potential leftover conflicting preset files from archiso/custom attempts
rm -f /etc/mkinitcpio.conf.d/archiso.conf # Remove config file if present
rm -f /etc/mkinitcpio.d/archiso.preset # Remove preset file if present
rm -f /etc/mkinitcpio.d/nonoosmkinit # Remove user's custom named file
