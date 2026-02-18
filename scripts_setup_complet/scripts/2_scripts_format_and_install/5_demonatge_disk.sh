#!/bin/bash
set -euo pipefail

echo "[+] Installation complete. Unmounting..."
sleep 3
umount -R /mnt || echo "[!] Warning: umount failed. Retry..."
if [[ -d /mnt/etc ]]; then
    echo "[!] Warning: /mnt still exists after umount. Retry..."
    umount -R /mnt
fi
if [[ -d /mnt/etc ]]; then
    echo "[!] Warning: /mnt still exists after umount. Retry..."
    umount -R /mnt
fi
if [[ -d /mnt/etc ]]; then
    echo "[!] Warning: /mnt still exists after umount. Retry..."
    umount -R /mnt
fi

if [[ -d /mnt/proc ]]; then
    echo "[!] Warning: /mnt still exists after umount. Retry..."
    umount -R /mnt
fi
echo "[!] SUCCESS. Remove USB and type 'reboot'."