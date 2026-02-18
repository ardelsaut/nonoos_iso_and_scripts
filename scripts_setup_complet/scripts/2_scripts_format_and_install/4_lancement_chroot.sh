#!/bin/bash
set -euo pipefail

 #--- Chroot Prep ---
echo "[+] Preparing chroot environment..."
mount --bind /dev /mnt/dev
mount --bind /proc /mnt/proc
mount --bind /sys /mnt/sys
mount --bind /run /mnt/run
if mountpoint -q /sys/firmware/efi/efivars; then
    mount --bind /sys/firmware/efi/efivars /mnt/sys/firmware/efi/efivars
else
    echo "[!] Warning: /sys/firmware/efi/efivars not found or not mounted on host."
fi

for file in /opt/nonoos/2_scripts_format_and_install/scripts_in_chroot/*.sh; do
    arch-chroot /mnt /bin/bash $file
done
