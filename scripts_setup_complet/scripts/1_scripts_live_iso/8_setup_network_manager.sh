#!/bin/bash
set -euo pipefail

# --- Charger la config partagée ---
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$HERE/config.sh"



echo -e "\n=== ajout du support network manager en live iso ==="



ln -sf /usr/lib/systemd/system/NetworkManager.service \
  "${CUSTOM_PROFILE}/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"

ln -sf /usr/lib/systemd/system/NetworkManager-dispatcher.service \
  "${CUSTOM_PROFILE}/airootfs/etc/systemd/system/dbus-org.freedesktop.nm-dispatcher.service"

ln -sf /usr/lib/systemd/system/NetworkManager-wait-online.service \
  "${CUSTOM_PROFILE}/airootfs/etc/systemd/system/network-online.target.wants/NetworkManager-wait-online.service"

echo -e "[+] Ajout du support ssh pour root effetue"