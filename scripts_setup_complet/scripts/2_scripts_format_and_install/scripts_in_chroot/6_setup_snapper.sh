#!/bin/bash
set -euo pipefail

# --- User's Snapper/Btrfs Workaround Sequence ---
echo "[+] Applying Snapper/Btrfs workaround sequence..."
echo "[+] Unmounting /.snapshots (lazy)..."
# Use || true to prevent script exit if unmount fails (e.g., not mounted)
umount -l /.snapshots || true

# Check if /.snapshots exists as a directory and remove it
if [[ -d /.snapshots ]]; then
    echo "[+] Removing existing /.snapshots directory..."
    rm -rf /.snapshots
fi

echo "[+] Running snapper create-config / ..."
# Allow snapper to fail without exiting the script, but show a warning
snapper --no-dbus -c root create-config / || echo "[!] Warning: snapper create-config failed. Proceeding anyway."
# snapper -c home create-config /home # This was commented out

echo "[+] Listing Btrfs subvolumes..."
btrfs subvolume list /

echo "[+] Deleting /.snapshots subvolume (if snapper created one)..."
# Attempt deletion, ignore error if it fails (e.g., not a subvolume, doesn't exist)
btrfs subvolume delete /.snapshots || echo "[!] Info: Failed to delete /.snapshots Btrfs subvolume (might not exist or not be a subvol)."

echo "[+] Creating /.snapshots as a directory..."
mkdir -p /.snapshots # Use -p for safety

echo "[+] Running mount -a to apply fstab changes..."
# Allow mount -a to report errors without exiting
mount -a || echo "[!] Warning: 'mount -a' reported errors. Check /etc/fstab, especially snapper entries."
echo "[+] Filesystem layout after workaround:"
# --- End of Workaround Sequence ---

if [[ -f "/etc/mkinitcpio.conf" ]]; then
    rm -f /etc/mkinitcpio.conf
fi
cat <<'EOF' >> /etc/mkinitcpio.conf
MODULES=()
BINARIES=()
FILES=()
HOOKS=(base udev autodetect microcode modconf kms keyboard keymap consolefont block encrypt lvm2 filesystems btrfs fsck resume)
EOF



echo "[+] Configuring GRUB to default to linux (not lts)..."

# 1️⃣ Ensure submenu disabled (so entries are top-level)
sed -i 's/^#\?GRUB_DISABLE_SUBMENU=.*/GRUB_DISABLE_SUBMENU=y/' /etc/default/grub || echo 'GRUB_DISABLE_SUBMENU=y' >> /etc/default/grub

# 2️⃣ Enable saved default mode
sed -i 's/^GRUB_DEFAULT=.*/GRUB_DEFAULT=saved/' /etc/default/grub
grep -q '^GRUB_SAVEDEFAULT=' /etc/default/grub \
    && sed -i 's/^GRUB_SAVEDEFAULT=.*/GRUB_SAVEDEFAULT=true/' /etc/default/grub \
    || echo 'GRUB_SAVEDEFAULT=true' >> /etc/default/grub


# 3️⃣ Regenerate grub config
grub-mkconfig -o /boot/grub/grub.cfg

# 4️⃣ Detect the normal linux entry automatically
NORMAL_ENTRY=$(grep "^menuentry" /boot/grub/grub.cfg | grep -v lts | head -n1 | cut -d"'" -f2)

if [[ -z "$NORMAL_ENTRY" ]]; then
    echo "[!] Could not detect normal linux entry automatically."
    exit 1
fi

echo "[+] Setting default entry to: $NORMAL_ENTRY"
grub-set-default "$NORMAL_ENTRY"

echo "[✓] GRUB now defaults to normal linux kernel."








echo "[+] Regenerating initramfs images for all kernels..."
mkinitcpio -P || { echo "[!!!] FATAL: mkinitcpio -P failed."; exit 1; }

snapper --no-dbus -c root create --description "Premier démarrage" || echo "[!] Warning: snapper create failed. Proceeding anyway."


echo "[+] Generating GRUB configuration file..."
grub-mkconfig -o /boot/grub/grub.cfg || { echo "[!!!] FATAL: grub-mkconfig failed."; exit 1; }
