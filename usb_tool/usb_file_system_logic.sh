#!/bin/bash
OS_DISK=$(lsblk -no PKNAME $(findmnt -n -o SOURCE /))

echo "=================================================="
echo "       🗂️  MULTI-FILESYSTEM FORMATTING ENGINE     "
echo "=================================================="
echo "Detected available storage drives (OS drive [$OS_DISK] hidden):"
echo "--------------------------------------------------"
lsblk -dno NAME,SIZE,MODEL,TRAN | grep -v "$OS_DISK" | grep -E "usb|sata|nvme"
echo "--------------------------------------------------"

read -p "Enter the drive letter to format (e.g., sdb, sdc): " TARGET_LETTER
TARGET_LETTER=$(echo "$TARGET_LETTER" | tr -d '[:space:]/')
TARGET_DEV="/dev/$TARGET_LETTER"

if [ -z "$TARGET_LETTER" ] || [ "$TARGET_LETTER" == "$OS_DISK" ] || [ ! -b "$TARGET_DEV" ]; then
  echo "❌ Invalid or protected drive selection. Exiting."
  exit 1
fi

echo -e "\nSelect target file system:"
echo "1) exFAT (Universal compatibility, supports files > 4GB)"
echo "2) NTFS  (Native Windows compatibility, robust journaling)"
echo "3) ext4  (Native Linux compatibility, retains permissions)"
read -p "Enter option (1-3): " FS_OPT

case $FS_OPT in
  1) FS_TYPE="exfat";;
  2) FS_TYPE="ntfs";;
  3) FS_TYPE="ext4";;
  *) echo "❌ Invalid selection." && exit 1;;
esac

read -p "Enter a label for your USB (Max 11 chars, Leave blank for default): " USB_LABEL
USB_LABEL=$(echo "$USB_LABEL" | tr -d '[:space:]' | cut -c 1-11)

echo -e "\n⚠️  CRITICAL WARNING ⚠️"
echo "Target Drive: $(lsblk -dno MODEL,SIZE "$TARGET_DEV")"
echo "Everything on this drive will be wiped and formatted as $FS_TYPE!"
echo "--------------------------------------------------"
read -p "Type 'FORMAT' to execute writing process: " CONFIRM
if [ "$CONFIRM" != "FORMAT" ]; then
  echo "Formatting process canceled."
  exit 1
fi

echo "⏳ Unmounting existing partitions..."
umount ${TARGET_DEV}* 2>/dev/null
wipefs -a "$TARGET_DEV"

echo "⏳ Re-partitioning drive layout..."
parted -s "$TARGET_DEV" mktable mkdos mkpart primary "$FS_TYPE" 0% 100%
partprobe "$TARGET_DEV"
sleep 1

echo "⏳ Constructing $FS_TYPE file system..."
TARGET_PART="${TARGET_DEV}1"

if [ "$FS_TYPE" == "exfat" ]; then
  # Ensure the exfat utilities are used
  if [ -z "$USB_LABEL" ]; then
    mkfs.exfat "$TARGET_PART"
  else
    mkfs.exfat -L "$USB_LABEL" "$TARGET_PART"
  fi
elif [ "$FS_TYPE" == "ntfs" ]; then
  # Quick format is applied to prevent heavy disk wearing
  if [ -z "$USB_LABEL" ]; then
    mkfs.ntfs -Q "$TARGET_PART"
  else
    mkfs.ntfs -Q -L "$USB_LABEL" "$TARGET_PART"
  fi
elif [ "$FS_TYPE" == "ext4" ]; then
  # Standard Linux ext4 block creation
  if [ -z "$USB_LABEL" ]; then
    mkfs.ext4 -F "$TARGET_PART"
  else
    mkfs.ext4 -F -L "$USB_LABEL" "$TARGET_PART"
  fi
fi

echo -e "\n✅ Success! USB drive successfully formatted to $FS_TYPE."
