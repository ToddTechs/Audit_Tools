#!/bin/bash
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "          🔐 ENCRYPTED VAULT PARTITIONER          "
echo "=================================================="
lsblk -dno NAME,SIZE,MODEL,TRAN | grep -v "$OS_DISK" | grep -E "usb|sata|nvme"
echo "--------------------------------------------------"

read -p "Enter drive letter to partition (e.g., sdb, sdc): " TARGET_LETTER
TARGET_LETTER=$(echo "$TARGET_LETTER" | tr -d '[:space:]/')
TARGET_DEV="/dev/$TARGET_LETTER"

if [ -z "$TARGET_LETTER" ] || [ "$TARGET_LETTER" == "$OS_DISK" ] || [ ! -b "$TARGET_DEV" ]; then
  echo "❌ Invalid drive selection."
  exit 1
fi

echo -e "\n⚠️ WARNING: This will format the entire drive into two new partitions."
read -p "Type 'CRYPTO' to confirm: " CONFIRM
if [ "$CONFIRM" != "CRYPTO" ]; then
  echo "Canceled."
  exit 1
fi

echo "⏳ Wiping layout and splitting drive (50% Public FAT32 / 50% Encrypted)..."
umount ${TARGET_DEV}* 2>/dev/null
wipefs -a "$TARGET_DEV"

# Create two partitions evenly split
parted -s "$TARGET_DEV" mktable mdos \
  mkpart primary fat32 0% 50% \
  mkpart primary ext4 50% 100%
partprobe "$TARGET_DEV"
sleep 1

echo "⏳ Formatting Public Partition (Partition 1)..."
mkfs.vfat -F 32 -n "PUBLIC" "${TARGET_DEV}1"

echo -e "\n🔒 Setting up Encrypted Vault (Partition 2)..."
echo "Please enter a strong password for your private partition when prompted:"
cryptsetup luksFormat "${TARGET_DEV}2"

echo "⏳ Opening vault to format internal file system..."
cryptsetup open "${TARGET_DEV}2" usb_vault_format
mkfs.ext4 -F -L "VAULT" /dev/mapper/usb_vault_format
cryptsetup close usb_vault_format

echo -e "\n✅ Success! USB split into 'PUBLIC' (FAT32) and an encrypted LUKS partition."
