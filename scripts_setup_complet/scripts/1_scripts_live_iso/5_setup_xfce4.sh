#!/bin/bash
set -euo pipefail


HERE="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
source "$HERE/config.sh"

echo -e "\n=== Ajout du DE xfce4 a root ==="

cat <<'EOF' >> "$CUSTOM_PROFILE/packages.x86_64"
xfce4-session
xfce4-panel
xfce4-settings
alacritty
xfwm4
thunar
xorg-server
xorg-xinit
xorg-xrandr
mesa
vulkan-intel
vivaldi
vivaldi-ffmpeg-codecs
htop
micro
paru
EOF


cat <<'EOF' >> "$CUSTOM_PROFILE/airootfs/root/.xinitrc"
#!/bin/sh

if [ -d "/etc/X11/xinit/xinitrc.d/" ] ; then
	for f in "/etc/X11/xinit/xinitrc.d"/?*.sh ; do
		[ -x "$f" ] && . "$f"
	done
	unset f
fi

exec startxfce4
EOF

chmod +x "$CUSTOM_PROFILE/airootfs/root/.xinitrc"
sed -i "/\\[\"\\/usr\\/local\\/bin\\/livecd-sound\"\\]=\"0:0:755\"/a\\  [\"/root/.xinitrc\"]=\"0:0:755\"" "$CUSTOM_PROFILE/profiledef.sh"

# cat <<'EOF' >> "$CUSTOM_PROFILE/airootfs/root/.zshrc"
# if [[ -z $DISPLAY ]] && [[ $(tty) == /dev/tty1 ]]; then
#     exec startx
# fi
# EOF





echo -e "[+] Ajout du DE xfce4 a root effetue"