#!/bin/bash
set -euo pipefail

echo "[+] Creating user nono with UID 1000 and setting passwords..."
groupadd sambashare
useradd -m -u 1000 -U -G wheel,lp,floppy,audio,video,users,scanner,sys,adm,log,network,power,uucp,rfkill,storage,optical,sambashare -s /bin/bash "nono"
echo "nono:nono" | chpasswd
echo "root:nono" | chpasswd

echo "[+] Configuring sudo for wheel group..."
mkdir -p /etc/sudoers.d
echo '%wheel ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/10-wheel-group
chmod 440 /etc/sudoers.d/10-wheel-group

if [ -f "/etc/sudoers.d/99_custom_nopasswd" ]; then
    sed -i "s/user/nono/g" /etc/sudoers.d/99_custom_nopasswd
fi

if [ -d "/opt/nonoos" ]; then
    cp -r /opt/nonoos /home/nono/nonoos
    chown -R nono:nono /home/nono/nonoos
fi
