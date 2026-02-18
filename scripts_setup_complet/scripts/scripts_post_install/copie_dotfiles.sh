#!/bin/bash
set -euo pipefail

echo "=== Étape 1 : Installation des fichiers dotfiles ==="


tar --zstd -xvpf /nono_backup.tar.zst \
  -C /home/nono \
  --same-owner \
  --ignore-failed-read \
  --warning=no-file-changed \
  --overwrite \
|| {
    status=$?
    [ "$status" -eq 1 ] || exit "$status"
}
