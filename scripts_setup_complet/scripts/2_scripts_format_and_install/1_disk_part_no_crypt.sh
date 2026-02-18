#!/bin/bash

set -euo pipefail

if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root."
   exit 1
fi

# --- Configuration Variables ---
readonly USERNAME="nono"
readonly PASSWORD="nono"
readonly HOSTNAME="nonoos"
readonly KEYBOARD_LAYOUT="es"
readonly LANGUAGE_LAYOUT="fr_FR"

# LVM Configuration
readonly LVM_VG_NAME="nonovg"
readonly LVM_LV_ROOT_NAME="root"
readonly LVM_LV_SWAP_NAME="swap"
readonly LVM_LV_SWAP_SIZE="8G"

# Partition Sizes
readonly EFI_PART_SIZE="+550M"
readonly BIOS_BOOT_PART_SIZE="+1M"

# Filesystem Options
readonly BTRFS_OPTS="defaults,compress=zstd,noatime,space_cache=v2"

echo "[+] Détection des disques en cours..."
declare -a disks_array
largest_size=0
largest_disk_name=""

# --- Disk Selection Logic ---
while IFS= read -r line; do
    read -r name size <<< "$line"
    if [[ "$size" =~ ^[0-9]+$ ]]; then
        disks_array+=("$name")
        if [ "$size" -gt "$largest_size" ]; then
            largest_size="$size"
            largest_disk_name="$name"
        fi
    fi
done < <(lsblk -dbno NAME,SIZE | grep -E -v '^zram|^loop|^sr')

if [ ${#disks_array[@]} -eq 0 ]; then
  echo "Aucun disque approprié trouvé. Veuillez vérifier les disques."
  read -rp "Appuyez sur Entrée pour quitter..."
  exit 1
fi

if [ -z "$largest_disk_name" ] && [ ${#disks_array[@]} -gt 0 ]; then
    echo "Impossible de déterminer le disque cible automatiquement. Veuillez sélectionner un disque."
    largest_disk_name=""
fi

echo "-------------------------------------"
lsblk | awk -v disks="${disks_array[*]}" '
BEGIN {
    split(disks, disk_list, " ")
    for (i in disk_list) {
        is_disk[disk_list[i]] = 1
    }
    disk_count = 0
}
NR == 1 { next }
($1 in is_disk) {
    disk_count++
    print "[" disk_count "] " $1 " (" $4 ")"
    next
}
/^[[:space:]]*[└├]─/ && $6 == "part" {
     match($0, /^[[:space:]]*([└├]─[^[:space:]]+)/, arr)
     print "    " arr[1]
     next
}'
echo "-------------------------------------"
echo

LARGEST_DISK_NAME=""
while true; do
    prompt_msg="Enter the number of the disk (1-${#disks_array[@]})"
    if [ -n "$largest_disk_name" ]; then
        prompt_msg+=" or press Enter for largest [$largest_disk_name]: "
    else
        prompt_msg+=": "
    fi
    read -rp "$prompt_msg" selection
    if [ -z "$selection" ]; then
        if [ -n "$largest_disk_name" ]; then
            LARGEST_DISK_NAME="$largest_disk_name"
            echo "$LARGEST_DISK_NAME"
            break
        else
            echo "Default selection not available. Please enter a number."
        fi
    elif [[ "$selection" =~ ^[0-9]+$ ]] && [ "$selection" -ge 1 ] && [ "$selection" -le ${#disks_array[@]} ]; then
        selected_disk_index=$((selection - 1))
        LARGEST_DISK_NAME="${disks_array[$selected_disk_index]}"
        echo "$LARGEST_DISK_NAME"
        break
    else
        error_msg="Invalid selection. Please enter a number between 1 and ${#disks_array[@]}"
        if [ -n "$largest_disk_name" ]; then
             error_msg+=", or press Enter."
        else
             error_msg+="."
        fi
        echo "$error_msg"
    fi
done

readonly DISK="/dev/${LARGEST_DISK_NAME}"
echo "[+] Disque cible sélectionné : ${DISK}"
cat >> /infos_disk_install.txt <<EOF
$DISK
EOF

# --- Disk Cleanup ---
echo "[+] On s'assure que le disque cible ${DISK} et ses partitions ne sont pas utilisés..."
echo "[+] Démonter quelques partitions montées sur ${DISK}..."
umount -R /mnt || true
umount -v ${DISK}* || true
swapoff -a || true

echo "[+] Désactivation de tous les groupes de volumes LVM sur ${DISK}..."
VGS_ON_DISK=$(pvs --noheadings -o vg_name ${DISK}* 2>/dev/null | sed 's/^\s*//' | sort -u || true)
if [[ -n "$VGS_ON_DISK" ]]; then
    echo "[+] Found VGs: ${VGS_ON_DISK}. Deactivating..."
    for vg in $VGS_ON_DISK; do
        if vgdisplay "$vg" &>/dev/null; then
            lvchange --yes -an "$vg" || echo "[!] Attention: Impossible de désactiver le VL $vg."
            vgchange --yes -an "$vg" || echo "[!] Attention: Impossible de désactiver le VG $vg."
        fi
    done
else
    echo "[+] Aucun groupe de volumes LVM trouvé sur les partition de ${DISK}."
fi
sleep 3

echo "[+] Wiping disk ${DISK}..."
wipefs --all --force --types LVM2_member ${DISK}* || true
wipefs --all --force "${DISK}"
sgdisk --zap-all "${DISK}"

echo "[+] Creating GPT partition table on ${DISK}..."
sgdisk --clear "${DISK}"

# --- Partitioning ---
echo "[+] Creating partitions for LVM (No Encryption)..."
sgdisk -n 1:0:${BIOS_BOOT_PART_SIZE} -t 1:ef02 -c 1:"BIOS boot partition" "${DISK}"
sgdisk -n 2:0:${EFI_PART_SIZE}       -t 2:ef00 -c 2:"EFI System Partition" "${DISK}"
# Note: Type 8e00 is Linux LVM
sgdisk -n 3:0:0                     -t 3:8e00 -c 3:"Linux LVM" "${DISK}"
sgdisk --attributes=1:set:2 "${DISK}"

echo "[+] Informing kernel about partition changes..."
sync
sleep 1
partprobe "${DISK}" || echo "[!] Warning: partprobe failed, continuing..."
sleep 1
blockdev --rereadpt "${DISK}" || echo "[!] Warning: blockdev --rereadpt failed, continuing..."
sleep 1
udevadm settle
sleep 3

readonly PART_EFI="2"
readonly PART_LVM="3"
readonly DISK_PART_EFI="${DISK}${PART_EFI}"
readonly DISK_PART_LVM="${DISK}${PART_LVM}"

echo "[+] Disk partitioning complete."

# --- LVM Setup (Directly on partition, NO LUKS) ---
echo "[+] Setting up LVM directly on ${DISK_PART_LVM}..."

# Create the Physical Volume (ajout de -ff et -y pour être sûr en mode script)
pvcreate -ff -y "${DISK_PART_LVM}"
vgcreate -y "${LVM_VG_NAME}" "${DISK_PART_LVM}"

# Create Logical Volumes (MODIFICATIONS ICI)
# On ajoute -y et --wipesignatures y pour supprimer les avertissements
lvcreate -y --wipesignatures y -L "${LVM_LV_SWAP_SIZE}" "${LVM_VG_NAME}" -n "${LVM_LV_SWAP_NAME}"
lvcreate -y --wipesignatures y -l 100%FREE "${LVM_VG_NAME}" -n "${LVM_LV_ROOT_NAME}"

readonly LVM_DEVICE_ROOT="/dev/${LVM_VG_NAME}/${LVM_LV_ROOT_NAME}"
readonly LVM_DEVICE_SWAP="/dev/${LVM_VG_NAME}/${LVM_LV_SWAP_NAME}"
readonly SWAP_MAPPER_PATH="/dev/mapper/${LVM_VG_NAME}-${LVM_LV_SWAP_NAME}"

echo "[+] LVM setup complete."
# --- Formatting ---
echo "[+] Formatting filesystems..."
mkfs.fat -F32 -n "ESP" "${DISK_PART_EFI}"
mkswap -L "SWAP" "${LVM_DEVICE_SWAP}"
mkfs.btrfs -L "ROOT" "${LVM_DEVICE_ROOT}"

# --- Subvolumes ---
echo "[+] Creating BTRFS subvolumes..."
mount "${LVM_DEVICE_ROOT}" /mnt
btrfs subvolume create /mnt/@
btrfs subvolume create /mnt/@home
btrfs subvolume create /mnt/@log
btrfs subvolume create /mnt/@snapshots
btrfs subvolume create /mnt/@tmp
umount /mnt
echo "[+] BTRFS subvolumes created."

# --- Mounting ---
echo "[+] Mounting filesystems with subvolumes..."
mount -o "subvol=@,${BTRFS_OPTS}" "${LVM_DEVICE_ROOT}" /mnt
mkdir -p /mnt/home
mkdir -p /mnt/var/log
mkdir -p /mnt/.snapshots
mkdir -p /mnt/tmp
mkdir -p /mnt/boot
mount -o "subvol=@home,${BTRFS_OPTS}" "${LVM_DEVICE_ROOT}" /mnt/home
mount -o "subvol=@log,${BTRFS_OPTS}" "${LVM_DEVICE_ROOT}" /mnt/var/log
mount -o "subvol=@snapshots,${BTRFS_OPTS}" "${LVM_DEVICE_ROOT}" /mnt/.snapshots
mount -o "subvol=@tmp,${BTRFS_OPTS}" "${LVM_DEVICE_ROOT}" /mnt/tmp
mount "${DISK_PART_EFI}" /mnt/boot
swapon "${SWAP_MAPPER_PATH}"

echo "[+] Filesystems mounted."
lsblk "${DISK}"
mount | grep /mnt

# echo "[+] Copying files from live environment rootfs (airootfs) to /mnt..."
# rsync -aAXv --info=progress2 / /mnt --exclude={"/dev/*","/proc/*","/sys/*","/tmp/*","/run/*","/mnt/*","/media/*","/lost+found","/home/*/.cache/*","/var/log/*","/var/tmp/*"}

echo "[+] Copying kernel and initramfs..."
ISO_BOOT_KERNEL_DIR="/run/archiso/bootmnt/arch/boot/x86_64"
TGT_BOOT_DIR="/mnt/boot"

if [[ ! -d "$ISO_BOOT_KERNEL_DIR" ]]; then
    echo "[!!!] FATAL: ISO kernel source directory ${ISO_BOOT_KERNEL_DIR} not found."
    exit 1
fi

cp -v "${ISO_BOOT_KERNEL_DIR}"/* "${TGT_BOOT_DIR}/" || { echo "[!!!] FATAL: Failed to copy kernel."; exit 1; }

# --- Fstab Generation ---
echo "[+] Generating fstab..."
mkdir -p /mnt/etc
genfstab -U /mnt >> /mnt/etc/fstab
echo "[+] fstab generated (before swap modification):"

echo "[+] Modifying fstab to use device path for LVM swap..."
sed -i "s|^UUID=.*[[:space:]]none[[:space:]]swap.*|${SWAP_MAPPER_PATH}    none    swap    defaults 0 0|" /mnt/etc/fstab
echo "[+] fstab modified:"






if [ ! -f /mnt/etc/vconsole.conf ]; then
    cat <<EOF > /mnt/etc/vconsole.conf
FONT=ter-v16n
KEYMAP=es
EOF
else
    echo "[!] Info: /mnt/etc/vconsole.conf already exists, skipping creation."
fi
