#!/bin/bash

set -euo pipefail

# --- Charger la config partagée ---
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$HERE/config.sh"

echo -e "\n=== Ajout de l'archive dotfiles. ==="

tar --zstd \
  --ignore-failed-read \
  --warning=no-file-changed \
  --exclude='Musique/02.Old/*' \
  --exclude='Documents/winboat' \
  --exclude='Drive/*' \
  --exclude='.cache' \
  --exclude='.cert' \
  --exclude='.codeium' \
  --exclude='.codex' \
  --exclude='*.log' \
  --exclude='*.iso' \
  --exclude='*.swp' \
  --exclude='*.tmp' \
  --exclude='node_modules' \
  --exclude='.local/share/Trash' \
  --exclude='.electron-gyp' \
  --exclude='.gemini' \
  --exclude='.gnupg' \
  --exclude='.goldencheetah' \
  --exclude='.npm' \
  --exclude='.pki' \
  --exclude='.screenlayout' \
  --exclude='.ssh' \
  --exclude='.var' \
  --exclude='.winboat' \
  --exclude='.wine' \
  --exclude='containers' \
  --exclude='device-activity-tracker' \
  --exclude='nonoOS-arch-iso' \
  --exclude='video' \
  --exclude='./Bureau/*.mp4' \
  --exclude='./Bureau/*.mkv' \
  --exclude='Vidéos' \
  --exclude='nonoOS-arch-iso' \
  --exclude='nono_backup.tar.zst' \
  -cvf /tmp/nono_backup.tar.zst \
  -C /home/nono . \
|| {
    status=$?
    [ "$status" -eq 1 ] || exit "$status"
}





# Copie de l'archive nono_backup.tar.zst dans /
echo "copie de nono_backup.tar.zst vers / dans iso"
mv "/tmp/nono_backup.tar.zst" "$CUSTOM_PROFILE/airootfs/nono_backup.tar.zst"
sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/nono_backup.tar.zst\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"