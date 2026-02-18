#!/bin/bash
set -euo pipefail

# --- Charger la config partagée ---
HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$HERE/config.sh"



[ -f $CUSTOM_PROFILE/efiboot/loader/entries/01-archiso-linux.conf ] && rm -f $CUSTOM_PROFILE/efiboot/loader/entries/01-archiso-linux.conf
cat > $CUSTOM_PROFILE/efiboot/loader/entries/01-archiso-linux.conf <<EOF
title    Arch Linux install medium (%ARCH%, UEFI)
sort-key 01
linux    /%INSTALL_DIR%/boot/%ARCH%/vmlinuz-linux
initrd   /%INSTALL_DIR%/boot/%ARCH%/initramfs-linux.img
options  archisobasedir=%INSTALL_DIR% archisosearchuuid=%ARCHISO_UUID% keymap=es
EOF



[ -f $CUSTOM_PROFILE/syslinux/archiso_sys-linux.cfg ] && rm -f $CUSTOM_PROFILE/syslinux/archiso_sys-linux.cfg
cat > $CUSTOM_PROFILE/syslinux/archiso_sys-linux.cfg <<EOF
LABEL arch
TEXT HELP
Boot the Arch Linux install medium on BIOS.
It allows you to install Arch Linux or perform system maintenance.
ENDTEXT
MENU LABEL Arch Linux install medium (%ARCH%, BIOS)
LINUX /%INSTALL_DIR%/boot/%ARCH%/vmlinuz-linux
INITRD /%INSTALL_DIR%/boot/%ARCH%/initramfs-linux.img
APPEND archisobasedir=%INSTALL_DIR% archisosearchuuid=%ARCHISO_UUID% keymap=es

# Accessibility boot option
LABEL archspeech
TEXT HELP
Boot the Arch Linux install medium on BIOS with speakup screen reader.
It allows you to install Arch Linux or perform system maintenance with speech feedback.
ENDTEXT
MENU LABEL Arch Linux install medium (%ARCH%, BIOS) with ^speech
LINUX /%INSTALL_DIR%/boot/%ARCH%/vmlinuz-linux
INITRD /%INSTALL_DIR%/boot/%ARCH%/initramfs-linux.img
APPEND archisobasedir=%INSTALL_DIR% archisosearchuuid=%ARCHISO_UUID% accessibility=on keymap=es
EOF

[ -f $CUSTOM_PROFILE/airootfs/etc/vconsole.conf ] && rm -f $CUSTOM_PROFILE/airootfs/etc/vconsole.conf
cat > $CUSTOM_PROFILE/airootfs/etc/vconsole.conf <<EOF
FONT=ter-v16n
KEYMAP=es
EOF