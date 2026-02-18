#!/bin/bash
set -euo pipefail


echo "[+] Configuring LightDM autologin..."
if [[ -f /etc/lightdm/lightdm.conf ]]; then
  sed -i "s/^autologin-user=.*/autologin-user=nono/" /etc/lightdm/lightdm.conf
else
  echo "[!] Info: /etc/lightdm/lightdm.conf not found, skipping autologin config."
fi
