#!/bin/bash
set -euo pipefail

echo "[+] Installing and configuring GRUB..."
echo "[+] Configuring /etc/default/grub..."
# Ensure the file exists
touch /etc/default/grub
sed -i "s/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT=\"splash\"/" /etc/default/grub
sed -i "s|^GRUB_CMDLINE_LINUX=.*|GRUB_CMDLINE_LINUX=\"root=/dev/mapper/nonovg-root\"|" /etc/default/grub
# Add GRUB_ENABLE_CRYPTODISK=y only if it's not already there
grep -qxF 'GRUB_ENABLE_CRYPTODISK=y' /etc/default/grub || echo 'GRUB_ENABLE_CRYPTODISK=y' >> /etc/default/grub

echo "[+] Installing GRUB bootloader..."
# Install for UEFI
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB --removable --recheck || { echo "[!!!] FATAL: GRUB UEFI install failed."; exit 1; }
# Install for BIOS/Legacy
DISK=$(cat /infos_disk_install.txt)
grub-install --target=i386-pc --recheck "${DISK}" || { echo "[!!!] FATAL: GRUB BIOS install failed."; exit 1; }
