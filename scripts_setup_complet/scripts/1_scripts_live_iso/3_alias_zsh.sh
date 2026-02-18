#!/bin/bash
set -euo pipefail

# --- Charger la config partagée ---
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$HERE/config.sh"



echo -e "\n=== Personnalisation des alias zsh ==="

[ ! -d "$CUSTOM_PROFILE/airootfs/root/" ] && mkdir -p "$CUSTOM_PROFILE/airootfs/root/"

echo 'alias lancement_installation="bash /opt/nonoos/lancement_installation.sh"' >> "$CUSTOM_PROFILE/airootfs/root/.zshrc"
# echo 'lancement_installation' >> "$CUSTOM_PROFILE/airootfs/root/.zshrc"

echo -e "[+] zsh personnalisé ajouté"


# printf "\nScripts are located in : A FOLDER\nto install them run : bash XXXX.sh\n" >> "$CUSTOM_PROFILE/airootfs/etc/motd"




