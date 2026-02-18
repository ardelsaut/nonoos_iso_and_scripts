#!/bin/bash
set -euo pipefail

# --- Charger la config partagée ---
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$HERE/config.sh"



echo -e "\n=== Personnalisation du MOTD ==="
MESSAGE1=$'\nScripts are located in : /opt/nonoos\nto install the system, run : bash /opt/nonoos/lancement_installation.sh\n'
printf "%s" "$MESSAGE1" >> "$MOTD_FILE"
MESSAGE2=$'Or run directly : lancement_installation\n'
printf "%s" "$MESSAGE2" >> "$MOTD_FILE"
echo -e "[+] MOTD personnalisé ajouté"


# printf "\nScripts are located in : A FOLDER\nto install them run : bash XXXX.sh\n" >> "$CUSTOM_PROFILE/airootfs/etc/motd"
