#!/bin/bash
set -euo pipefail

# --- 9. INJECTION DES FICHIERS (DOTFILES) ---
readonly CONFIG_SOURCE="/opt/nonoos"
if [ ! -d "/mnt/opt" ]; then
    echo "[+] Info: /mnt/opt does not exist, creating..."
    mkdir "/mnt/opt"
else
    echo "[!] Info: /mnt/opt already exists, skipping creation."
fi
if [ -d "$CONFIG_SOURCE" ]; then
    echo "[+] Copying $CONFIG_SOURCE to /mnt/$CONFIG_SOURCE..."
    cp -r "$CONFIG_SOURCE" "/mnt/$CONFIG_SOURCE"
else
    echo "[!] Info: $CONFIG_SOURCE not found, skipping copy."
fi


cp /infos_disk_install.txt /mnt/infos_disk_install.txt

if [ -f "/nono_backup.tar.zst" ]; then
    echo "[+] Copying /nono_backup.tar.zst to /mnt/nono_backup.tar.zst..."
    cp /nono_backup.tar.zst /mnt/nono_backup.tar.zst
fi
