#!/bin/bash
set -euo pipefail

# --- Configuration Robuste du Chemin ---
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
SCRIPTS_DIR="$HERE/scripts/1_scripts_live_iso"


# --- Chargement de la config partagée ---
source "$SCRIPTS_DIR/config.sh"


echo "Dossier cible (Script Location) : $HERE"


# --- On s'assure de la bonne installation des dépendances ---
echo "=== Étape 1 : Vérification des dépendances ==="
if ! pacman -Qs archiso > /dev/null; then
    echo "[!] Installation de archiso..."
    sudo pacman -S --needed --noconfirm archiso
fi


# --- Mise en place du dossier de travail ---
echo -e "\n=== Étape 2 : Nettoyage et création du dossier de travail : ==="
echo -e "\n=== $OUT_DIR ==="
[ -d "$WORKING_DIR" ] && sudo rm -rf "$WORKING_DIR"
mkdir -p "$OUT_DIR"


# --- On copie le dossier RELENG ---
echo -e "\n=== Étape 3 : Copie du profil 'releng' ==="
cp -r "$PROFILE_SRC" "$CUSTOM_PROFILE"


# --- On lance les scripts de personnalisation dans : scripts/1_scripts_live_iso/*.sh
echo -e "\n=== Étape 4 : On lance les scripts de personnalisation ==="
for file in "$SCRIPTS_DIR"/*.sh; do
    if [ -f "$file" ]; then
        script_name="$(basename "$file")"
        echo -e "\n--- Exécution : $script_name ---"
        bash "$file"
    fi
done

# read -rp "attente verif pour keyboard"
echo -e "\n=== Étape 4 : Lancement du build (mkarchiso) ==="
sudo mkarchiso -v -w "$WORK_DIR" -o "$OUT_DIR" "$CUSTOM_PROFILE"

echo -e "\n=== Étape 5 : Extraction de l'ISO vers $HERE ==="
ISO_FILE=$(ls "$OUT_DIR"/archlinux-*-x86_64.iso 2>/dev/null || true)
if [ -f "$ISO_FILE" ]; then
    [ -f "$HERE/archlinux-personnalized-x86_64.iso" ] && rm -f "$HERE/archlinux-personnalized-x86_64.iso"
    mv "$ISO_FILE" "$HERE/archlinux-personnalized-x86_64.iso"
    echo "[+] Succès : ISO copiée dans $HERE"
    sudo rm -rf "$WORKING_DIR"
else
    echo "[!] Erreur : Fichier ISO non trouvé dans $OUT_DIR"
    exit 1
fi


