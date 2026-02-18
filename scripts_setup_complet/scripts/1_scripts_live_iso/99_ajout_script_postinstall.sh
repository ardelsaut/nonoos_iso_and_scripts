#!/bin/bash

set -euo pipefail

# --- Charger la config partagée ---
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$HERE/config.sh"

echo -e "\n=== Ajout des scripts postinstall. ==="



# Copie des scripts_post_install dans /opt/nonoos
sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"
[ ! -d "$CUSTOM_PROFILE/airootfs/opt/nonoos/scripts_post_install" ] && mkdir -p "$CUSTOM_PROFILE/airootfs/opt/nonoos/scripts_post_install"
sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos/scripts_post_install\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"
for file in "$HERE"/../scripts_post_install/*.sh; do
    base="${file##*/}"
    echo "copie de $base vers /opt/nonoos/scripts_post_install dans iso"
    cp "$file" "$CUSTOM_PROFILE/airootfs/opt/nonoos/scripts_post_install"
    sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos/scripts_post_install/$base\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"
done


# Copie des 2_scripts_format_and_install dans /opt/nonoos
sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"
[ ! -d "$CUSTOM_PROFILE/airootfs/opt/nonoos/2_scripts_format_and_install" ] && mkdir -p "$CUSTOM_PROFILE/airootfs/opt/nonoos/2_scripts_format_and_install"
sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos/2_scripts_format_and_install\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"
for file in "$HERE"/../2_scripts_format_and_install/*.sh; do
    base="${file##*/}"
    echo "copie de $base vers /opt/nonoos/2_scripts_format_and_install dans iso"
    cp "$file" "$CUSTOM_PROFILE/airootfs/opt/nonoos/2_scripts_format_and_install"
    sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos/2_scripts_format_and_install/$base\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"
done

# Copie des 2_scripts_format_and_install/scripts_in_chroot dans /opt/nonoos
sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"
mkdir -p "$CUSTOM_PROFILE/airootfs/opt/nonoos/2_scripts_format_and_install/scripts_in_chroot"
[ ! -d "$CUSTOM_PROFILE/airootfs/opt/nonoos/2_scripts_format_and_install/scripts_in_chroot" ] && mkdir -p "$CUSTOM_PROFILE/airootfs/opt/nonoos/2_scripts_format_and_install/scripts_in_chroot"
sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos/2_scripts_format_and_install/scripts_in_chroot\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"
for file in "$HERE"/../2_scripts_format_and_install/scripts_in_chroot/*.sh; do
    base="${file##*/}"
    echo "copie de $base vers /opt/nonoos/2_scripts_format_and_install/scripts_in_chroot dans iso"
    cp "$file" "$CUSTOM_PROFILE/airootfs/opt/nonoos/2_scripts_format_and_install/scripts_in_chroot"
    sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos/2_scripts_format_and_install/scripts_in_chroot/$base\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"
done






# Copie du scripts 'lancement_installation.sh' vers /opt/nonoos/
echo "copie de lancement_installation.sh vers /opt/nonoos/ dans iso"
cp "$HERE/../lancement_installation.sh" "$CUSTOM_PROFILE/airootfs/opt/nonoos/lancement_installation.sh"
sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/opt/nonoos/lancement_installation.sh\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"



echo "[+] Ajout des scripts post-install effectue"